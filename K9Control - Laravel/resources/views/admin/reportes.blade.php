<div x-on:imprimir-reporte.window="setTimeout(()=>{window.print();$wire.set('verTodo',false)},400)">
<style>@media print{.sidebar,.topbar,.no-print{display:none!important}.main-area{margin:0!important;width:100%!important}.page-content{padding:0!important}}</style>
<div class="page-heading no-print"><div><h1>Reportes</h1><p>Resumen general de la operación de K9 CONTROL.</p></div><button class="btn btn-orange" wire:click="$toggle('panel')">{{ $panel ? 'Ocultar generador' : 'Generar reportes' }}</button></div>
@if($panel)
<section class="panel-card form-panel section-gap">
    <div class="no-print">
        <div class="panel-title"><h2>Generar reporte</h2></div>
        <div class="form-grid">
            <div class="field"><label>Reporte</label><select class="search-input" wire:model.live="reporte">@foreach($tipos as $k => $t)<option value="{{ $k }}">{{ $t }}</option>@endforeach</select></div>
            @if($usaFechas)
            <div class="field"><label>Desde</label><input type="date" class="search-input" wire:model="desde"></div>
            <div class="field"><label>Hasta</label><input type="date" class="search-input" wire:model="hasta">@error('hasta')<small class="field-error">{{ $message }}</small>@enderror</div>
            @endif
            @if($usaEstado)
            <div class="field"><label>Estado</label><select class="search-input" wire:model="estado"><option value="">Todos</option><option>Pendiente</option><option>En Proceso</option><option>Realizado</option><option>Cancelado</option></select></div>
            @endif
        </div>
        <div style="margin-top:14px">
            <button class="btn btn-orange" wire:click="generar">Generar</button>
            @if($generado)
            <button class="btn btn-outline" wire:click="exportar">Exportar CSV (Excel)</button>
            <button class="btn btn-outline" wire:click="imprimir">Imprimir / PDF</button>
            @endif
        </div>
    </div>
    @if($generado && $filas)
    <h2 style="margin-top:18px">{{ $tipos[$reporte] }}</h2>
    <div class="table-scroll"><table>
        <thead><tr>@foreach($columnas as $et)<th>{{ $et }}</th>@endforeach</tr></thead>
        <tbody>@forelse($filas as $f)<tr>@foreach(array_keys($columnas) as $c)<td>{{ $f->$c }}</td>@endforeach</tr>@empty<tr><td colspan="{{ count($columnas) }}" class="empty">Sin datos para los filtros seleccionados.</td></tr>@endforelse</tbody>
    </table></div>
    @if($filas instanceof \Illuminate\Pagination\LengthAwarePaginator)<div class="pagination no-print">{{ $filas->links() }}</div>@endif
    @endif
</section>
@endif
<div class="stats-grid"><article class="stat-card"><span>Clientes</span><strong>{{ $clientes }}</strong><small>Usuarios con rol Cliente</small></article><article class="stat-card"><span>Mascotas</span><strong>{{ $mascotas }}</strong><small>Expedientes registrados</small></article><article class="stat-card"><span>Servicios</span><strong>{{ $servicios }}</strong><small>Servicios disponibles</small></article><article class="stat-card"><span>Atenciones</span><strong>{{ array_sum($estados->toArray()) }}</strong><small>Procedimientos registrados</small></article></div><div class="dashboard-grid section-gap"><section class="panel-card"><h2>Procesos por estado</h2>@php($total=max(1,array_sum($estados->toArray())))@foreach(['Pendiente','En Proceso','Realizado','Cancelado'] as $estado)<div class="report-row"><div><span>{{ $estado }}</span><b>{{ $estados[$estado] ?? 0 }}</b></div><div class="report-track"><span style="width:{{ (($estados[$estado] ?? 0)/$total)*100 }}%"></span></div></div>@endforeach</section><section class="panel-card"><h2>Servicios más solicitados</h2>@forelse($porServicio as $s)<div class="report-service"><span>{{ $s->nombre_servicio }}</span><b>{{ $s->procedimientos_count }}</b></div>@empty<p class="muted">No hay datos disponibles.</p>@endforelse</section></div></div>
