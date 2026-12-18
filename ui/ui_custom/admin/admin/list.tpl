{include file="sections/header.tpl"}

<div class="row">
    <div class="col-sm-12">
        <div class="panel panel-hovered mb20 panel-primary">
            <div class="panel-heading">
                <span>{Lang::T('Manage Administrator')}</span>
            </div>
            <div class="panel-body" style="padding: 0;">
                <form id="site-search" method="post" action="{Text::url('settings/users/')}">
                    <input type="hidden" name="csrf_token" value="{$csrf_token}">
                    <div class="nux-toolbar">
                        <div class="nux-field" style="flex: 1 1 240px; min-width: 180px;">
                            <label for="adminSearch">{Lang::T('Search')}</label>
                            <div class="nux-search">
                                <i class="ph-bold ph-magnifying-glass search-icon"></i>
                                <input type="text" id="adminSearch" name="search" value="{$search|escape:'html'}"
                                    class="form-control" placeholder="{Lang::T('Search by Username')}...">
                            </div>
                        </div>
                        <div class="nux-toolbar-actions">
                            {if $search neq ''}
                                <a href="{Text::url('settings/users')}" class="btn btn-default">{Lang::T('Reset')}</a>
                            {/if}
                            <a href="{Text::url('settings/users-add')}" class="btn btn-primary">
                                <i class="ph-bold ph-plus"></i> {Lang::T('Add New Administrator')}
                            </a>
                        </div>
                    </div>
                </form>

                <div class="table-responsive">
                    <table class="table table-hover table-condensed">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>{Lang::T('Username')}</th>
                                <th>{Lang::T('Full Name')}</th>
                                <th>{Lang::T('Phone')}</th>
                                <th>{Lang::T('Email')}</th>
                                <th>{Lang::T('Type')}</th>
                                <th>{Lang::T('Location')}</th>
                                <th>{Lang::T('Agent')}</th>
                                <th>{Lang::T('Last Login')}</th>
                                <th class="text-center" style="width: 76px;">{Lang::T('Manage')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $d as $ds}
                                <tr {if $ds['status'] != 'Active'}class="danger"{/if}>
                                    <td>{$ds['id']}</td>
                                    <td><a href="{Text::url('settings/users-view/',$ds['id'])}">{$ds['username']}</a></td>
                                    <td>{$ds['fullname']|escape:'html'}</td>
                                    <td>{if $ds['phone'] neq ''}{$ds['phone']}{else}&mdash;{/if}</td>
                                    <td>{if $ds['email'] neq ''}{$ds['email']}{else}&mdash;{/if}</td>
                                    <td><span class="pill">{$ds['user_type']}</span></td>
                                    <td>
                                        {assign var='loc' value=$ds['city']}
                                        {if $ds['subdistrict'] neq ''}{if $loc neq ''}{assign var='loc' value="`$loc`, "}{/if}{assign var='loc' value="`$loc``$ds['subdistrict']`"}{/if}
                                        {if $ds['ward'] neq ''}{if $loc neq ''}{assign var='loc' value="`$loc`, "}{/if}{assign var='loc' value="`$loc``$ds['ward']`"}{/if}
                                        {if $loc neq ''}{$loc}{else}&mdash;{/if}
                                    </td>
                                    <td>
                                        {if $ds['root']}
                                            <a href="{Text::url('settings/users-view/', $ds['root'])}">{$admins[$ds['root']]}</a>
                                        {else}&mdash;{/if}
                                    </td>
                                    <td>{if $ds['last_login']}{Lang::timeElapsed($ds['last_login'])}{else}&mdash;{/if}</td>
                                    <td class="text-center" style="white-space: nowrap;">
                                        <div class="dropdown nux-row-actions" style="display:inline-block;">
                                            <button type="button" class="btn btn-default btn-xs dropdown-toggle"
                                                data-toggle="dropdown" aria-haspopup="true" aria-expanded="false"
                                                aria-label="{Lang::T('Manage')}" title="{Lang::T('Manage')}">
                                                <i class="ph-bold ph-dots-three"></i>
                                            </button>
                                            <ul class="dropdown-menu dropdown-menu-right">
                                                <li>
                                                    <a href="{Text::url('settings/users-view/',$ds['id'])}">
                                                        <i class="ph-bold ph-eye"></i> {Lang::T('View')}
                                                    </a>
                                                </li>
                                                <li>
                                                    <a href="{Text::url('settings/users-edit/',$ds['id'])}">
                                                        <i class="ph-bold ph-pencil-simple"></i> {Lang::T('Edit')}
                                                    </a>
                                                </li>
                                                {if ($_admin['id']) neq ($ds['id'])}
                                                    <li class="divider"></li>
                                                    <li>
                                                        <a href="{Text::url('settings/users-delete/',$ds['id'])}" id="{$ds['id']}"
                                                            style="color: var(--danger);"
                                                            onclick="return ask(this, '{Lang::T('Delete')}?')">
                                                            <i class="ph-bold ph-trash" style="color: var(--danger);"></i> {Lang::T('Delete')}
                                                        </a>
                                                    </li>
                                                {/if}
                                            </ul>
                                        </div>
                                    </td>
                                </tr>
                            {foreachelse}
                                <tr>
                                    <td colspan="10">
                                        <div class="nux-empty">
                                            <i class="ph-bold ph-users"></i>
                                            <strong>{Lang::T('No administrators found')}</strong>
                                            <span>{Lang::T('Try a different search term.')}</span>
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
                var menuH = menu.offsetHeight || 120;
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
