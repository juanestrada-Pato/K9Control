<div>
    <div class="page-heading"><div><h1>Gestión de {{ $titulo }}</h1></div><button class="btn btn-orange" wire:click="nuevo">+ Nuevo</button></div>
    @if(session('success'))<div class="alert-success">{{ session('success') }}</div>@endif
    @if($errors->any())<div class="alert-error">{{ $errors->first() }}</div>@endif
    @if($formulario)
    <section class="panel-card form-panel"><form wire:submit="guardar" class="form-grid">
        @foreach($campos as $c)
        <div class="field full" wire:key="{{ $entidad }}-{{ $c[0] }}"><label>{{ $c[1] }}</label>
            @if($c[2] === 'select')<select wire:model="datos.{{ $c[0] }}"><option value="">Selecciona…</option>@foreach($c[4] as $v => $t)<option value="{{ $v }}">{{ $t }}</option>@endforeach</select>
            @elseif($c[2] === 'textarea')<textarea rows="3" wire:model="datos.{{ $c[0] }}"></textarea>
            @else<input type="{{ $c[2] }}" wire:model="datos.{{ $c[0] }}">@endif
        </div>
        @endforeach
        <div class="field full form-actions"><button type="button" class="btn btn-outline" wire:click="cancelar">Cancelar</button><button class="btn btn-orange">Guardar</button></div>
    </form></section>
    @endif
    <section class="panel-card">
        <input class="search-input" type="search" wire:model.live.debounce.300ms="buscar" placeholder="Buscar...">
        <div class="table-scroll"><table><tbody>
            @forelse($filas as $f)
            <tr wire:key="{{ $entidad }}-{{ $f['id'] }}"><td>{{ $f['texto'] }}</td><td class="card-actions">
                <button wire:click="editar({{ $f['id'] }})">Editar</button>
                @if($entidad !== 'novedades')
                @php($accion = in_array($entidad, ['clientes','especialistas','administradores']) ? ($f['inactivo'] ? 'Activar' : 'Desactivar') : ($entidad === 'citas' ? 'Cancelar cita' : 'Eliminar'))
                <button class="danger-link" wire:click="borrar({{ $f['id'] }})" wire:confirm="¿{{ $accion }}?">{{ $accion }}</button>
                @endif
            </td></tr>
            @empty<tr><td class="empty">No hay registros.</td></tr>@endforelse
        </tbody></table></div>
    </section>
</div>
