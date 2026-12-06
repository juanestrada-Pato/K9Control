<?php
namespace App\Livewire\Admin;

use App\Models\Procedimiento;
use App\Models\Servicio;
use App\Models\Usuario;
use App\Models\Mascota;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Livewire\Component;
use Livewire\WithPagination;

class Reportes extends Component
{
    use WithPagination;

    public const TIPOS = [
        'procesos' => 'Procesos y atenciones',
        'clientes' => 'Clientes y mascotas',
        'servicios' => 'Servicios más solicitados',
        'especialistas' => 'Carga por especialista',
        'hospedajes' => 'Hospedajes',
        'novedades' => 'Novedades',
    ];

    public bool $panel = false;
    public bool $generado = false;
    public bool $verTodo = false;   // true solo mientras se imprime
    public string $reporte = 'procesos';
    public ?string $desde = null;
    public ?string $hasta = null;
    public string $estado = '';

    public function mount(): void
    {
        abort_unless(auth()->user()->rol?->nombre_rol === 'Administrador', 403);
    }

    public function updated($campo): void
    {
        if ($campo === 'reporte') { $this->estado = ''; $this->desde = $this->hasta = null; }
        $this->generado = false;
        $this->resetPage();
    }

    public function generar(): void
    {
        $this->validate([
            'reporte' => ['required', 'in:' . implode(',', array_keys(self::TIPOS))],
            'desde' => ['nullable', 'date'],
            'hasta' => ['nullable', 'date', 'after_or_equal:desde'],
            'estado' => ['nullable', 'in:Pendiente,En Proceso,Realizado,Cancelado'],
        ]);
        $this->resetPage();
        $this->generado = true;
    }

    /** Descarga CSV directamente desde este componente (abre bien en Excel). */
    public function exportar()
    {
        $this->generar();
        [$columnas, $q] = $this->consulta();

        return response()->streamDownload(function () use ($columnas, $q) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF");
            fputcsv($out, array_values($columnas), ';');
            foreach ($q->cursor() as $fila) {
                fputcsv($out, array_map(fn ($c) => $fila->$c ?? '', array_keys($columnas)), ';');
            }
            fclose($out);
        }, 'reporte_' . $this->reporte . '_' . now()->format('Ymd_His') . '.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    public function imprimir(): void
    {
        $this->generar();
        $this->verTodo = true;
        $this->dispatch('imprimir-reporte');
    }

    /** [columnas => etiquetas, query] armados con JOIN directo sobre las tablas. */
    private function consulta(): array
    {
        $dueno = "CONCAT(c.nombre,' ',c.apellidos)";

        switch ($this->reporte) {
            case 'clientes':
                $cols = ['cliente' => 'Cliente', 'correo' => 'Correo', 'telefono' => 'Teléfono', 'mascota' => 'Mascota', 'raza' => 'Raza', 'edad' => 'Edad', 'precauciones' => 'Precauciones'];
                $q = DB::table('usuarios as c')
                    ->join('rol as r', 'r.id_rol', '=', 'c.id_rol')->where('r.nombre_rol', 'Cliente')
                    ->leftJoin('mascota as m', 'm.id_usuarios', '=', 'c.id_usuarios')
                    ->selectRaw("$dueno as cliente, c.correo, c.telefono, m.nombre as mascota, m.raza, m.edad, m.precauciones")
                    ->orderBy('c.nombre');
                break;

            case 'servicios':
                $cols = ['servicio' => 'Servicio', 'total' => 'Total', 'pendientes' => 'Pendientes', 'en_proceso' => 'En proceso', 'realizados' => 'Realizados', 'cancelados' => 'Cancelados'];
                $q = DB::table('servicios as s')
                    ->leftJoin('procedimientos as p', 'p.id_servicio', '=', 's.id_servicio')
                    ->selectRaw("s.nombre_servicio as servicio, COUNT(p.id_procedimiento) as total,
                        COALESCE(SUM(p.estado='Pendiente'),0) as pendientes, COALESCE(SUM(p.estado='En Proceso'),0) as en_proceso,
                        COALESCE(SUM(p.estado='Realizado'),0) as realizados, COALESCE(SUM(p.estado='Cancelado'),0) as cancelados")
                    ->groupBy('s.id_servicio', 's.nombre_servicio')->orderByDesc('total');
                break;

            case 'especialistas':
                $cols = ['especialista' => 'Especialista', 'correo' => 'Correo', 'asignados' => 'Asignados', 'pendientes' => 'Pendientes', 'en_proceso' => 'En proceso', 'realizados' => 'Realizados'];
                $q = DB::table('usuarios as c')
                    ->join('rol as r', 'r.id_rol', '=', 'c.id_rol')->where('r.nombre_rol', 'Especialista')
                    ->leftJoin('procedimientos as p', 'p.id_especialista', '=', 'c.id_usuarios')
                    ->selectRaw("$dueno as especialista, c.correo, COUNT(p.id_procedimiento) as asignados,
                        COALESCE(SUM(p.estado='Pendiente'),0) as pendientes, COALESCE(SUM(p.estado='En Proceso'),0) as en_proceso,
                        COALESCE(SUM(p.estado='Realizado'),0) as realizados")
                    ->groupBy('c.id_usuarios', 'c.nombre', 'c.apellidos', 'c.correo')->orderByDesc('asignados');
                break;

            case 'hospedajes':
                $cols = ['mascota' => 'Mascota', 'cliente' => 'Cliente', 'fecha_inicio' => 'Ingreso', 'fecha_fin' => 'Salida', 'dias' => 'Días'];
                $q = DB::table('hospedaje as h')
                    ->join('mascota as m', 'm.id_mascota', '=', 'h.id_mascota')
                    ->join('usuarios as c', 'c.id_usuarios', '=', 'm.id_usuarios')
                    ->selectRaw("m.nombre as mascota, $dueno as cliente, h.fecha_inicio, h.fecha_fin, DATEDIFF(h.fecha_fin, h.fecha_inicio) as dias")
                    ->orderByDesc('h.fecha_inicio');
                if ($this->desde) $q->whereDate('h.fecha_inicio', '>=', $this->desde);
                if ($this->hasta) $q->whereDate('h.fecha_inicio', '<=', $this->hasta);
                break;

            case 'novedades':
                $cols = ['fecha' => 'Fecha', 'tipo_novedad' => 'Tipo', 'mascota' => 'Mascota', 'cliente' => 'Cliente', 'descripcion' => 'Descripción'];
                $q = DB::table('novedades as n')
                    ->join('mascota as m', 'm.id_mascota', '=', 'n.id_mascota')
                    ->join('usuarios as c', 'c.id_usuarios', '=', 'm.id_usuarios')
                    ->selectRaw("n.fecha, n.tipo_novedad, m.nombre as mascota, $dueno as cliente, n.descripcion")
                    ->orderByDesc('n.fecha');
                if ($this->desde) $q->whereDate('n.fecha', '>=', $this->desde);
                if ($this->hasta) $q->whereDate('n.fecha', '<=', $this->hasta);
                break;

            default: // procesos
                $cols = ['fecha_inicio' => 'Fecha', 'hora_inicio' => 'Hora', 'servicio' => 'Servicio', 'mascota' => 'Mascota', 'cliente' => 'Cliente', 'especialista' => 'Especialista', 'estado' => 'Estado', 'notas' => 'Notas'];
                $q = DB::table('procedimientos as p')
                    ->join('servicios as s', 's.id_servicio', '=', 'p.id_servicio')
                    ->join('mascota as m', 'm.id_mascota', '=', 'p.id_mascota')
                    ->join('usuarios as c', 'c.id_usuarios', '=', 'm.id_usuarios')
                    ->leftJoin('usuarios as e', 'e.id_usuarios', '=', 'p.id_especialista')
                    ->selectRaw("p.fecha_inicio, p.hora_inicio, s.nombre_servicio as servicio, m.nombre as mascota, $dueno as cliente,
                        CONCAT(e.nombre,' ',e.apellidos) as especialista, p.estado, p.notas")
                    ->orderByDesc('p.fecha_inicio');
                if ($this->desde) $q->whereDate('p.fecha_inicio', '>=', $this->desde);
                if ($this->hasta) $q->whereDate('p.fecha_inicio', '<=', $this->hasta);
                if ($this->estado) $q->where('p.estado', $this->estado);
        }

        return [$cols, $q];
    }

    public function render()
    {
        $columnas = [];
        $filas = null;
        if ($this->generado) {
            [$columnas, $q] = $this->consulta();
            $filas = $this->verTodo ? $q->get() : $q->paginate(15);
        }

        return view('admin.reportes', [
            'clientes' => Usuario::whereHas('rol', fn ($q) => $q->where('nombre_rol', 'Cliente'))->count(),
            'mascotas' => Mascota::count(),
            'servicios' => Servicio::count(),
            'estados' => Procedimiento::selectRaw('estado, COUNT(*) as total')->groupBy('estado')->pluck('total', 'estado'),
            'porServicio' => Servicio::withCount('procedimientos')->get(),
            'tipos' => self::TIPOS,
            'columnas' => $columnas,
            'filas' => $filas,
            'usaFechas' => in_array($this->reporte, ['procesos', 'hospedajes', 'novedades'], true),
            'usaEstado' => $this->reporte === 'procesos',
        ])->layout('layouts.app');
    }
}
