{include file="sections/header.tpl"}

<div class="row">
    <div class="col-sm-12">
        <div class="panel panel-hovered mb20 panel-primary">
            <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
                <span>{Lang::T('Port Pool')} - VPN Tunnels</span>
                <a class="btn btn-default btn-sm" title="{Lang::T('Sync')}" href="{Text::url('')}pool/sync"
                    onclick="return ask(this, '{Lang::T('This will sync/send IP port to Mikrotik')}?')">
                    <i class="ph-bold ph-arrows-clockwise" aria-hidden="true"></i> {Lang::T('Sync')}
                </a>
            </div>
            <div class="panel-body" style="padding: 0;">
                <form id="site-search" method="post" action="{Text::url('')}pool/port/">
                    <div class="nux-toolbar">
                        <div class="nux-field" style="flex: 1 1 240px; min-width: 180px;">
                            <label for="portSearch">{Lang::T('Search')}</label>
                            <div class="nux-search">
                                <i class="ph-bold ph-magnifying-glass search-icon"></i>
                                <input type="text" id="portSearch" name="name" class="form-control"
                                    placeholder="{Lang::T('Search by Name')}...">
                            </div>
                        </div>
                        <div class="nux-toolbar-actions">
                            <a href="{Text::url('')}pool/add-port" class="btn btn-primary">
                                <i class="ph-bold ph-plus"></i> {Lang::T('New port')}
                            </a>
                        </div>
                    </div>
                </form>

                <div class="table-responsive">
                    <table class="table table-hover table-condensed">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>{Lang::T('Port Name')}</th>
                                <th>{Lang::T('Public IP')}</th>
                                <th>{Lang::T('Range Port')}</th>
                                <th>{Lang::T('Routers')}</th>
                                <th class="text-center" style="width: 76px;">{Lang::T('Manage')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $d as $ds}
                                <tr>
                                    <td>{$ds['id']}</td>
                                    <td>{$ds['port_name']}</td>
                                    <td>{$ds['public_ip']}</td>
                                    <td>{$ds['range_port']}</td>
                                    <td>{$ds['routers']}</td>
                                    <td class="text-center" style="white-space: nowrap;">
                                        <div class="dropdown nux-row-actions" style="display:inline-block;">
                                            <button type="button" class="btn btn-default btn-xs dropdown-toggle"
                                                data-toggle="dropdown" aria-haspopup="true" aria-expanded="false"
                                                aria-label="{Lang::T('Manage')}" title="{Lang::T('Manage')}">
                                                <i class="ph-bold ph-dots-three"></i>
                                            </button>
                                            <ul class="dropdown-menu dropdown-menu-right">
                                                <li>
                                                    <a href="{Text::url('')}pool/edit-port/{$ds['id']}">
                                                        <i class="ph-bold ph-pencil-simple"></i> {Lang::T('Edit')}
                                                    </a>
                                                </li>
                                                <li class="divider"></li>
                                                <li>
                                                    <a href="{Text::url('')}pool/delete-port/{$ds['id']}" id="{$ds['id']}"
                                                        style="color: var(--danger);"
                                                        onclick="return ask(this, '{Lang::T('Delete')}?')">
                                                        <i class="ph-bold ph-trash" style="color: var(--danger);"></i> {Lang::T('Delete')}
                                                    </a>
                                                </li>
                                            </ul>
                                        </div>
                                    </td>
                                </tr>
                            {foreachelse}
                                <tr>
                                    <td colspan="6">
                                        <div class="nux-empty">
                                            <i class="ph-bold ph-network"></i>
                                            <strong>{Lang::T('No port pools found')}</strong>
                                            <span>{Lang::T('Create a new port pool to get started.')}</span>
                                        </div>
                                    </td>
                                </tr>
                            {/foreach}
                        </tbody>
                    </table>
                </div>
                {include file="pagination.tpl"}
                <div class="bs-callout bs-callout-info" id="callout-navbar-role" style="margin: 16px;">
                    <h4>{Lang::T('Create expired Internet Plan')}</h4>
                    <p>{Lang::T('When customer expired, you can move it to Expired Internet Plan')}</p>
                </div>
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
