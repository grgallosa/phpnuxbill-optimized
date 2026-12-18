{include file="sections/header.tpl"}

<div class="row">
    <div class="col-sm-12">
        <div class="panel panel-hovered mb20 panel-primary">
            <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
                <span>{Lang::T('Optical Distribution Point List')}</span>
                <a class="btn btn-default btn-sm" title="{Lang::T('Map')}" href="{Text::url('')}odp/maps">
                    <i class="ph-bold ph-map-pin" aria-hidden="true"></i> {Lang::T('Map')}
                </a>
            </div>
            <div class="panel-body" style="padding: 0;">
                <form id="site-search" method="post" action="{Text::url('')}odp/list/">
                    <div class="nux-toolbar">
                        <div class="nux-field" style="flex: 1 1 240px; min-width: 180px;">
                            <label for="odpSearch">{Lang::T('Search')}</label>
                            <div class="nux-search">
                                <i class="ph-bold ph-magnifying-glass search-icon"></i>
                                <input type="text" id="odpSearch" name="name" class="form-control"
                                    placeholder="{Lang::T('Search by Name')}..." value="{$name|escape:'html'}">
                            </div>
                        </div>
                        <div class="nux-toolbar-actions">
                            {if $name neq ''}
                                <a href="{Text::url('')}odp/list" class="btn btn-default">{Lang::T('Reset')}</a>
                            {/if}
                            <a href="{Text::url('')}odp/add" class="btn btn-primary">
                                <i class="ph-bold ph-plus"></i> {Lang::T('New odp')}
                            </a>
                        </div>
                    </div>
                </form>

                <div class="table-responsive">
                    <table class="table table-hover table-condensed">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>{Lang::T('Name')}</th>
                                <th>{Lang::T('Port Amount')}</th>
                                <th>{Lang::T('Attenuation')}</th>
                                <th>{Lang::T('Address')}</th>
                                <th>{Lang::T('Covarage')}</th>
                                <th class="text-center">{Lang::T('Coordinates')}</th>
                                <th class="text-center" style="width: 76px;">{Lang::T('Action')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $d as $ds}
                                <tr>
                                    <td>{$ds['id']}</td>
                                    <td>{$ds['name']}</td>
                                    <td>{$ds['port_amount']}</td>
                                    <td>{$ds['attenuation']}</td>
                                    <td>{if $ds['address'] neq ''}{$ds['address']}{else}&mdash;{/if}</td>
                                    <td>{$ds['coverage']} m</td>
                                    <td class="text-center">
                                        {if $ds['coordinates']}
                                            <a href="https://www.google.com/maps/dir//{$ds['coordinates']}/" target="_blank"
                                                class="btn btn-default btn-xs" title="{$ds['coordinates']}">
                                                <i class="ph-bold ph-map-pin"></i>
                                            </a>
                                        {else}&mdash;{/if}
                                    </td>
                                    <td class="text-center" style="white-space: nowrap;">
                                        <div class="dropdown nux-row-actions" style="display:inline-block;">
                                            <button type="button" class="btn btn-default btn-xs dropdown-toggle"
                                                data-toggle="dropdown" aria-haspopup="true" aria-expanded="false"
                                                aria-label="{Lang::T('Action')}" title="{Lang::T('Action')}">
                                                <i class="ph-bold ph-dots-three"></i>
                                            </button>
                                            <ul class="dropdown-menu dropdown-menu-right">
                                                <li>
                                                    <a href="{Text::url('')}odp/edit/{$ds['id']}">
                                                        <i class="ph-bold ph-pencil-simple"></i> {Lang::T('Edit')}
                                                    </a>
                                                </li>
                                                <li class="divider"></li>
                                                <li>
                                                    <a href="{Text::url('')}odp/delete/{$ds['id']}"
                                                        style="color: var(--danger);"
                                                        onclick="return ask(this, '{Lang::T('Are you sure you want to delete this ODP?')}')">
                                                        <i class="ph-bold ph-trash" style="color: var(--danger);"></i> {Lang::T('Delete')}
                                                    </a>
                                                </li>
                                            </ul>
                                        </div>
                                    </td>
                                </tr>
                            {foreachelse}
                                <tr>
                                    <td colspan="8">
                                        <div class="nux-empty">
                                            <i class="ph-bold ph-network"></i>
                                            <strong>{Lang::T('No ODPs found')}</strong>
                                            <span>{Lang::T('Add a new Optical Distribution Point to get started.')}</span>
                                        </div>
                                    </td>
                                </tr>
                            {/foreach}
                        </tbody>
                    </table>
                </div>
                {include file="pagination.tpl"}
            </div>
        </div>
    </div>
</div>

{literal}
<script>
document.addEventListener('DOMContentLoaded', function() {
    document.querySelectorAll('.nux-row-actions .dropdown-toggle').forEach(function(trigger) {
        trigger.addEventListener('click', function() {
            var wrap = trigger.closest('.nux-row-actions');
            var menu = wrap ? wrap.querySelector('.dropdown-menu') : null;
            if (!wrap || !menu) return;
            window.requestAnimationFrame(function() {
                if (!wrap.classList.contains('open')) return;
                var rect = trigger.getBoundingClientRect();
                menu.style.position = 'fixed';
                menu.style.left = 'auto';
                menu.style.right = Math.max(8, window.innerWidth - rect.right) + 'px';
                var menuH = menu.offsetHeight || 100;
                if (rect.bottom + menuH + 8 > window.innerHeight && rect.top > menuH + 8) {
                    menu.style.top = (rect.top - menuH - 4) + 'px';
                } else {
                    menu.style.top = (rect.bottom + 4) + 'px';
                }
            });
        });
    });
});
</script>
{/literal}
{include file="sections/footer.tpl"}
