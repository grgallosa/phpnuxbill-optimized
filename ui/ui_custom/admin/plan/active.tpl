{include file="sections/header.tpl"}

<div class="row">
    <div class="col-sm-12">
        <div class="panel panel-hovered mb20 panel-primary">
            <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
                <span>{Lang::T('Active Customers')}</span>
                {if in_array($_admin['user_type'],['SuperAdmin','Admin'])}
                    <a class="btn btn-default btn-sm" title="{Lang::T('Sync')}" href="{Text::url('')}plan/sync"
                        onclick="return ask(this, '{Lang::T("This will sync dan send Customer active package to Mikrotik")}?')">
                        <i class="ph-bold ph-arrows-clockwise" aria-hidden="true"></i> {Lang::T("Sync")}
                    </a>
                {/if}
            </div>
            <div class="panel-body" style="padding: 0;">
                <form id="site-search" method="post" action="{Text::url('')}plan/list/">
                    <div class="nux-toolbar">
                        <div class="nux-field" style="flex: 1 1 200px; min-width: 170px;">
                            <label for="activeSearch">{Lang::T('Search')}</label>
                            <div class="nux-search">
                                <i class="ph-bold ph-magnifying-glass search-icon"></i>
                                <input type="text" id="activeSearch" name="search" class="form-control"
                                    placeholder="{Lang::T('Search')}..." value="{$search|escape:'html'}">
                            </div>
                        </div>
                        <div class="nux-field">
                            <label for="router">{Lang::T('Location')}</label>
                            <select class="form-control" id="router" name="router" style="min-width: 130px;">
                                <option value="">{Lang::T('All')}</option>
                                {foreach $routers as $r}
                                    <option value="{$r}" {if $router eq $r}selected{/if}>{$r}</option>
                                {/foreach}
                            </select>
                        </div>
                        <div class="nux-field">
                            <label for="plan">{Lang::T('Plan Name')}</label>
                            <select class="form-control" id="plan" name="plan" style="min-width: 140px;">
                                <option value="">{Lang::T('All')}</option>
                                {foreach $plans as $p}
                                    <option value="{$p['id']}" {if $plan eq $p['id']}selected{/if}>{$p['name_plan']}</option>
                                {/foreach}
                            </select>
                        </div>
                        <div class="nux-field">
                            <label for="status">{Lang::T('Status')}</label>
                            <select class="form-control" id="status" name="status" style="min-width: 115px;">
                                <option value="-">{Lang::T('All')}</option>
                                <option value="on" {if $status eq 'on'}selected{/if}>{Lang::T('Active')}</option>
                                <option value="off" {if $status eq 'off'}selected{/if}>{Lang::T('Expired')}</option>
                            </select>
                        </div>
                        <div class="nux-toolbar-actions">
                            {if $search neq '' || $router neq '' || $plan neq '' || ($status neq '' && $status neq '-')}
                                <a class="btn btn-default" href="{Text::url('')}plan/list" title="{Lang::T('Reset')}">
                                    {Lang::T('Reset')}
                                </a>
                            {/if}
                            <a href="{Text::url('')}plan/recharge" class="btn btn-primary">
                                <i class="ph-bold ph-plus"></i> {Lang::T("Recharge Account")}
                            </a>
                        </div>
                    </div>
                </form>

                <div class="table-responsive">
                    <table id="datatable" class="table table-hover table-condensed">
                        <thead>
                            <tr>
                                <th>{Lang::T("Username")}</th>
                                <th>{Lang::T("Full Name")}</th>
                                <th>{Lang::T("Plan Name")}</th>
                                <th>{Lang::T("Type")}</th>
                                <th>{Lang::T("Created On")}</th>
                                <th>{Lang::T("Expires On")}</th>
                                <th>{Lang::T("Method")}</th>
                                <th>{Lang::T("Location")}</th>
                                <th class="text-center" style="width: 76px;">{Lang::T("Manage")}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $d as $ds}
                                <tr {if $ds['status']=='off'}class="danger"{/if}>
                                    <td>
                                        {if $ds['customer_id'] == '0'}
                                            <a href="{Text::url('plan/voucher/&search=')}{$ds['username']}">{$ds['username']}</a>
                                        {else}
                                            <a href="{Text::url('customers/viewu/')}{$ds['username']}">{$ds['username']}</a>
                                        {/if}
                                    </td>
                                    <td>{if $ds['fullname'] neq ''}{$ds['fullname']|escape:'html'}{else}&mdash;{/if}</td>
                                    <td>
                                        {if $ds['type'] == 'Hotspot'}
                                            <a href="{Text::url('')}services/edit/{$ds['plan_id']}">{$ds['namebp']}</a>
                                            <span api-get-text="{Text::url('')}autoload/customer_is_active/{$ds['username']}/{$ds['plan_id']}"><span class="nux-skel nux-skel-dot" aria-hidden="true"></span></span>
                                        {elseif $ds['type'] == 'PPPOE'}
                                            <a href="{Text::url('')}services/pppoe-edit/{$ds['plan_id']}">{$ds['namebp']}</a>
                                            <span api-get-text="{Text::url('')}autoload/customer_is_active/{$ds['username']}/{$ds['plan_id']}"><span class="nux-skel nux-skel-dot" aria-hidden="true"></span></span>
                                        {elseif $ds['type'] == 'VPN'}
                                            <a href="{Text::url('')}services/vpn-edit/{$ds['plan_id']}">{$ds['namebp']}</a>
                                        {/if}
                                    </td>
                                    <td>{$ds['type']}</td>
                                    <td>{Lang::dateAndTimeFormat($ds['recharged_on'],$ds['recharged_time'])}</td>
                                    <td>{Lang::dateAndTimeFormat($ds['expiration'],$ds['time'])}</td>
                                    <td>{$ds['method']}</td>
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
                                                    <a href="{Text::url('')}plan/edit/{$ds['id']}">
                                                        <i class="ph-bold ph-pencil-simple"></i> {Lang::T("Edit")}
                                                    </a>
                                                </li>
                                                {if $ds['status']=='off' && $_c['extend_expired']}
                                                    <li>
                                                        <a href="javascript:extend('{$ds['id']}')">
                                                            <i class="ph-bold ph-clock"></i> {Lang::T("Extend")}
                                                        </a>
                                                    </li>
                                                {/if}
                                                {if in_array($_admin['user_type'],['SuperAdmin','Admin'])}
                                                    <li class="divider"></li>
                                                    <li>
                                                        <a href="{Text::url('')}plan/delete/{$ds['id']}" id="{$ds['id']}"
                                                            style="color: var(--danger);"
                                                            onclick="return ask(this, '{Lang::T("Delete")}?')">
                                                            <i class="ph-bold ph-trash" style="color: var(--danger);"></i> {Lang::T("Delete")}
                                                        </a>
                                                    </li>
                                                {/if}
                                            </ul>
                                        </div>
                                    </td>
                                </tr>
                            {foreachelse}
                                <tr>
                                    <td colspan="9">
                                        <div class="nux-empty">
                                            <i class="ph-bold ph-ticket"></i>
                                            <strong>{Lang::T('No active customers found')}</strong>
                                            <span>{Lang::T('Try adjusting your search or filter criteria.')}</span>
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

<script>
    document.addEventListener('DOMContentLoaded', function() {
        var form = document.getElementById('site-search');
        ['router', 'plan', 'status'].forEach(function(id) {
            var el = document.getElementById(id);
            if (el && form) {
                el.addEventListener('change', function() { form.submit(); });
            }
        });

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

    function extend(idP) {
        var res = prompt("Extend for many days?", "3");
        if (res) {
            if (confirm("Extend for " + res + " days?")) {
                window.location.href = "{Text::url('plan/extend/')}" + idP + "/" + res + "{Text::isQA('? or &')}stoken={App::getToken()}";
            }
        }
    }
</script>

{include file="sections/footer.tpl"}
