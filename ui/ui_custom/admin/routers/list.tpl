{include file="sections/header.tpl"}

<div class="row">
    <div class="col-sm-12">
        <div class="panel panel-hovered mb20 panel-primary">
            <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
                <span>{Lang::T('Routers')}</span>
                <a class="btn btn-default btn-sm" title="{Lang::T('Map')}" href="{Text::url('')}routers/maps">
                    <i class="ph-bold ph-map-pin" aria-hidden="true"></i> {Lang::T('Map')}
                </a>
            </div>
            <div class="panel-body" style="padding: 0;">
                <form id="site-search" method="post" action="{Text::url('')}routers/list/">
                    <div class="nux-toolbar">
                        <div class="nux-field" style="flex: 1 1 240px; min-width: 180px;">
                            <label for="routerSearch">{Lang::T('Search')}</label>
                            <div class="nux-search">
                                <i class="ph-bold ph-magnifying-glass search-icon"></i>
                                <input type="text" id="routerSearch" name="name" class="form-control"
                                    placeholder="{Lang::T('Search by Name')}...">
                            </div>
                        </div>
                        <div class="nux-toolbar-actions">
                            <a href="{Text::url('')}routers/add" class="btn btn-primary">
                                <i class="ph-bold ph-plus"></i> {Lang::T('New Router')}
                            </a>
                        </div>
                    </div>
                </form>

                <div class="table-responsive">
                    <table class="table table-hover table-condensed">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>{Lang::T('Router Name')}</th>
                                <th>{Lang::T('IP Address')}</th>
                                <th>{Lang::T('Username')}</th>
                                <th>{Lang::T('Description')}</th>
                                {if $_c['router_check']}
                                    <th>{Lang::T('Online Status')}</th>
                                    <th>{Lang::T('Last Seen')}</th>
                                {/if}
                                <th>{Lang::T('Status')}</th>
                                <th class="text-center" style="width: 76px;">{Lang::T('Manage')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $d as $ds}
                                <tr {if $ds['enabled'] != 1}class="danger" title="disabled"{/if}>
                                    <td>{$ds['id']}</td>
                                    <td>
                                        {if $ds['coordinates']}
                                            <a href="https://www.google.com/maps/dir//{$ds['coordinates']}/" target="_blank"
                                                class="btn btn-default btn-xs" title="{$ds['coordinates']}" style="margin-right:4px;">
                                                <i class="ph-bold ph-map-pin"></i>
                                            </a>
                                        {/if}
                                        {$ds['name']}
                                    </td>
                                    <td style="color: transparent; text-shadow: 0 0 6px var(--text-3); transition: color .12s, text-shadow .12s;"
                                        onmouseleave="this.style.color='transparent';this.style.textShadow='0 0 6px var(--text-3)';"
                                        onmouseenter="this.style.color='var(--text)';this.style.textShadow='none';">{$ds['ip_address']}</td>
                                    <td style="color: transparent; text-shadow: 0 0 6px var(--text-3); transition: color .12s, text-shadow .12s;"
                                        onmouseleave="this.style.color='transparent';this.style.textShadow='0 0 6px var(--text-3)';"
                                        onmouseenter="this.style.color='var(--text)';this.style.textShadow='none';">{$ds['username']}</td>
                                    <td>{if $ds['description'] neq ''}{$ds['description']}{else}&mdash;{/if}</td>
                                    {if $_c['router_check']}
                                        <td>
                                            <span class="pill {if $ds['status'] == 'Online'}pill-success{else}pill-danger{/if}">
                                                {if $ds['status'] == 'Online'}{Lang::T('Online')}{else}{Lang::T('Offline')}{/if}
                                            </span>
                                        </td>
                                        <td>{if $ds['last_seen']}{$ds['last_seen']}{else}&mdash;{/if}</td>
                                    {/if}
                                    <td>
                                        <span class="pill {if $ds['enabled'] == 1}pill-success{else}pill-warning{/if}">
                                            {if $ds['enabled'] == 1}{Lang::T('Enabled')}{else}{Lang::T('Disabled')}{/if}
                                        </span>
                                    </td>
                                    <td class="text-center" style="white-space: nowrap;">
                                        <div class="dropdown nux-row-actions" style="display:inline-block;">
                                            <button type="button" class="btn btn-default btn-xs dropdown-toggle"
                                                data-toggle="dropdown" aria-haspopup="true" aria-expanded="false"
                                                aria-label="{Lang::T('Manage')}" title="{Lang::T('Manage')}">
                                                <i class="ph-bold ph-dots-three"></i>
                                            </button>
                                            <ul class="dropdown-menu dropdown-menu-right">
                                                <li>
                                                    <a href="{Text::url('')}routers/edit/{$ds['id']}">
                                                        <i class="ph-bold ph-pencil-simple"></i> {Lang::T('Edit')}
                                                    </a>
                                                </li>
                                                <li class="divider"></li>
                                                <li>
                                                    <a href="{Text::url('')}routers/delete/{$ds['id']}" id="{$ds['id']}"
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
                                    <td colspan="{if $_c['router_check']}9{else}7{/if}">
                                        <div class="nux-empty">
                                            <i class="ph-bold ph-network"></i>
                                            <strong>{Lang::T('No routers found')}</strong>
                                            <span>{Lang::T('Add your first router to get started.')}</span>
                                        </div>
                                    </td>
                                </tr>
                            {/foreach}
                        </tbody>
                    </table>
                </div>
                {include file="pagination.tpl"}
                <div class="bs-callout bs-callout-info" id="callout-navbar-role" style="margin: 16px;">
                    <h4>{Lang::T('Check if Router Online?')}</h4>
                    <p>{Lang::T('To check whether the Router is online or not, please visit the following page')}
                        <a href="{Text::url('')}settings/miscellaneous#router_check" target="_blank">{Lang::T('Cek Now')}</a>
                    </p>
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
