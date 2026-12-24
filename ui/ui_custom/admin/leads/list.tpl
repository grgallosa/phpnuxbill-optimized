{include file="sections/header.tpl"}
<style>
    .nux-leads-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
        flex-wrap: wrap;
        margin-bottom: 16px;
    }
    .nux-leads-title {
        margin: 0;
        font-size: 22px;
        font-weight: 650;
        letter-spacing: -.02em;
        color: var(--text);
    }
    .nux-leads-sub {
        display: flex;
        align-items: center;
        gap: 6px;
        margin-top: 2px;
        font-size: 12.5px;
        color: var(--text-3);
    }
    body.modern-skin-dark .nux-lead-card {
        color: inherit;
        text-decoration: none;
        cursor: pointer;
    }
    body.modern-skin-dark .nux-lead-card:hover,
    body.modern-skin-dark .nux-lead-card:focus {
        color: inherit;
        text-decoration: none;
        border-color: var(--border-strong);
    }
    body.modern-skin-dark .nux-lead-card.is-active {
        border-color: var(--blue);
        box-shadow: 0 0 0 1px var(--blue-ring), var(--shadow-sm);
    }
    body.modern-skin-dark .nux-lead-card.is-active .nux-metric-label {
        color: var(--blue);
    }
    body.modern-skin-dark .nux-filter-panel .panel-heading {
        display: flex;
        align-items: center;
        gap: 8px;
    }
    body.modern-skin-dark .nux-filter-panel .panel-body {
        padding: 0;
    }
    body.modern-skin-dark .nux-filter-panel .nux-toolbar {
        border-bottom: 0;
        background: transparent;
        border-radius: 0 0 var(--radius-lg) var(--radius-lg);
    }
    .nux-lead-name {
        font-weight: 600;
        color: var(--text);
        display: block;
    }
    .nux-lead-sub {
        font-size: 12px;
        color: var(--text-3);
        display: block;
    }
    .nux-lead-action-form {
        margin: 0;
        padding: 0;
    }
    .nux-lead-action-btn {
        display: flex;
        align-items: center;
        gap: 8px;
        width: 100%;
        padding: 7px 12px;
        border: 0;
        background: transparent;
        color: var(--text-2);
        font-size: 13px;
        text-align: left;
        cursor: pointer;
        border-radius: var(--radius-sm);
    }
    .nux-lead-action-btn:hover {
        background: var(--hover);
        color: var(--text);
    }
    .nux-lead-action-btn.is-danger {
        color: var(--danger);
    }
    .nux-lead-action-btn.is-danger:hover {
        background: rgba(239, 68, 68, .1);
        color: var(--danger);
    }
    @media (max-width: 767px) {
        .nux-leads-table .nux-col-hide-sm {
            display: none;
        }
    }
</style>

<div class="nux-leads-header">
    <div>
        <h1 class="nux-leads-title">{Lang::T('Leads')}</h1>
        <div class="nux-leads-sub">
            <i class="ph-bold ph-user-plus" aria-hidden="true"></i>
            <span>{$total_leads|default:0} {Lang::T('Applications from landing page')}</span>
        </div>
    </div>
    <div>
        <a href="https://fndsnet.com/#apply" target="_blank" rel="noopener noreferrer" class="btn btn-default btn-sm">
            <i class="ph-bold ph-arrow-square-out" aria-hidden="true"></i> {Lang::T('Open Landing Form')}
        </a>
    </div>
</div>

<div class="row nux-metrics" style="margin-bottom: 0;">
    <div class="col-lg-3 col-md-3 col-sm-6 col-xs-6">
        <a href="{Text::url('leads/list&status=pending')}" class="nux-metric nux-lead-card{if $filter eq 'pending'} is-active{/if}">
            <div class="nux-metric-head">
                <span class="nux-metric-label">{Lang::T('Pending')}</span>
                <span class="nux-metric-icon tone-amber"><i class="ph-bold ph-clock" aria-hidden="true"></i></span>
            </div>
            <div class="nux-metric-value">{$status_counts['pending']|default:0}</div>
        </a>
    </div>
    <div class="col-lg-3 col-md-3 col-sm-6 col-xs-6">
        <a href="{Text::url('leads/list&status=surveyed')}" class="nux-metric nux-lead-card{if $filter eq 'surveyed'} is-active{/if}">
            <div class="nux-metric-head">
                <span class="nux-metric-label">{Lang::T('Surveyed')}</span>
                <span class="nux-metric-icon tone-blue"><i class="ph-bold ph-map-pin" aria-hidden="true"></i></span>
            </div>
            <div class="nux-metric-value">{$status_counts['surveyed']|default:0}</div>
        </a>
    </div>
    <div class="col-lg-3 col-md-3 col-sm-6 col-xs-6">
        <a href="{Text::url('leads/list&status=installed')}" class="nux-metric nux-lead-card{if $filter eq 'installed'} is-active{/if}">
            <div class="nux-metric-head">
                <span class="nux-metric-label">{Lang::T('Installed')}</span>
                <span class="nux-metric-icon tone-green"><i class="ph-bold ph-check-circle" aria-hidden="true"></i></span>
            </div>
            <div class="nux-metric-value">{$status_counts['installed']|default:0}</div>
        </a>
    </div>
    <div class="col-lg-3 col-md-3 col-sm-6 col-xs-6">
        <a href="{Text::url('leads/list&status=rejected')}" class="nux-metric nux-lead-card{if $filter eq 'rejected'} is-active{/if}">
            <div class="nux-metric-head">
                <span class="nux-metric-label">{Lang::T('Rejected')}</span>
                <span class="nux-metric-icon tone-red"><i class="ph-bold ph-x-circle" aria-hidden="true"></i></span>
            </div>
            <div class="nux-metric-value">{$status_counts['rejected']|default:0}</div>
        </a>
    </div>
</div>

<div class="row">
    <div class="col-sm-12">
        <form id="leads-search" method="get" action="{Text::url('leads/list')}">
            <input type="hidden" name="_route" value="leads/list">
            <div class="panel panel-hovered mb20 nux-filter-panel">
                <div class="panel-heading">
                    <i class="ph-bold ph-funnel" aria-hidden="true"></i>
                    <span>{Lang::T('Filters')}</span>
                </div>
                <div class="panel-body">
                    <div class="nux-toolbar">
                        <div class="nux-field" style="flex: 1 1 240px; min-width: 180px;">
                            <label for="leadSearch">{Lang::T('Search')}</label>
                            <div class="nux-search">
                                <i class="ph-bold ph-magnifying-glass search-icon" aria-hidden="true"></i>
                                <input type="text" id="leadSearch" name="search" class="form-control"
                                    placeholder="{Lang::T('Search name, email, barangay, plan, or #ref...')}"
                                    value="{$search|escape:'html'}">
                            </div>
                        </div>
                        <div class="nux-field">
                            <label for="leadStatus">{Lang::T('Status')}</label>
                            <select class="form-control" id="leadStatus" name="status" style="min-width: 140px;" onchange="this.form.submit()">
                                <option value="all" {if $filter eq 'all'}selected{/if}>{Lang::T('All')} ({$total_leads|default:0})</option>
                                {foreach $statuses as $st}
                                <option value="{$st}" {if $filter eq $st}selected{/if}>{$st|ucfirst} ({$status_counts[$st]|default:0})</option>
                                {/foreach}
                            </select>
                        </div>
                        <div class="nux-toolbar-actions">
                            {if $search neq '' || $filter neq 'all'}
                            <a href="{Text::url('leads/list')}" class="btn btn-default" title="{Lang::T('Reset')}">
                                <i class="ph-bold ph-arrow-counter-clockwise" aria-hidden="true"></i> {Lang::T('Reset')}
                            </a>
                            {/if}
                        </div>
                    </div>
                </div>
            </div>
        </form>

        <div class="panel panel-hovered mb20 panel-primary">
            <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
                <span>{Lang::T('Fiber Applications')}</span>
                <span class="pill" style="font-size:11.5px;">{if $filter eq 'all'}{Lang::T('All')}{else}{$filter|ucfirst}{/if}</span>
            </div>
            <div class="panel-body" style="padding: 0;">
                <div class="table-responsive">
                    <table class="table table-hover table-condensed nux-leads-table" style="margin-bottom:0;">
                        <thead>
                            <tr>
                                <th class="nux-col-hide-sm" style="width: 72px;">#</th>
                                <th>{Lang::T('Applicant')}</th>
                                <th class="nux-col-hide-sm">{Lang::T('Plan')}</th>
                                <th class="nux-col-hide-sm">{Lang::T('Location')}</th>
                                <th>{Lang::T('Status')}</th>
                                <th class="nux-col-hide-sm">{Lang::T('Submitted')}</th>
                                <th class="text-center" style="width: 76px;">{Lang::T('Manage')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $leads as $lead}
                                {assign var="pMeta" value=$plan_catalog[$lead['plan_slug']]|default:null}
                                <tr>
                                    <td class="nux-col-hide-sm text-muted">#{$lead['id']}</td>
                                    <td>
                                        <a href="{Text::url('leads/view/', $lead['id'])}" class="nux-lead-name">{$lead['full_name']|escape:'html'}</a>
                                        <span class="nux-lead-sub">
                                            {$lead['email']|escape:'html'}{if $lead['phone'] neq ''} &middot; {$lead['phone']|escape:'html'}{/if}
                                        </span>
                                    </td>
                                    <td class="nux-col-hide-sm">
                                        {if $pMeta}
                                            <span style="font-weight:500;">{$pMeta['name']}</span>
                                            <span class="nux-lead-sub">{$pMeta['speed']} &middot; {$pMeta['price']}</span>
                                        {else}
                                            {$lead['plan_slug']|escape:'html'}
                                        {/if}
                                    </td>
                                    <td class="nux-col-hide-sm">
                                        <span>{$lead['barangay']|escape:'html'}</span>
                                        {if $lead['landmark'] neq ''}
                                            <span class="nux-lead-sub">{$lead['landmark']|escape:'html'|truncate:45}</span>
                                        {/if}
                                    </td>
                                    <td>
                                        {if $lead['status'] eq 'installed'}
                                            <span class="pill pill-success">{Lang::T('Installed')}</span>
                                        {elseif $lead['status'] eq 'surveyed'}
                                            <span class="pill pill-info">{Lang::T('Surveyed')}</span>
                                        {elseif $lead['status'] eq 'rejected'}
                                            <span class="pill pill-danger">{Lang::T('Rejected')}</span>
                                        {else}
                                            <span class="pill pill-warning">{Lang::T('Pending')}</span>
                                        {/if}
                                    </td>
                                    <td class="nux-col-hide-sm text-muted" style="white-space:nowrap;">
                                        {Lang::dateTimeFormat($lead['created_at'])}
                                    </td>
                                    <td class="text-center">
                                        <div class="btn-group nux-row-actions">
                                            <button type="button" class="btn btn-default btn-xs dropdown-toggle"
                                                data-toggle="dropdown" aria-haspopup="true" aria-expanded="false"
                                                aria-label="{Lang::T('Actions')}">
                                                <i class="ph-bold ph-dots-three" aria-hidden="true"></i>
                                            </button>
                                            <ul class="dropdown-menu dropdown-menu-right" style="padding:4px; min-width:170px;">
                                                <li>
                                                    <a href="{Text::url('leads/view/', $lead['id'])}" class="nux-lead-action-btn" style="text-decoration:none;">
                                                        <i class="ph-bold ph-eye" aria-hidden="true"></i> {Lang::T('View & Map Pin')}
                                                    </a>
                                                </li>
                                                {if $lead['status'] neq 'surveyed'}
                                                <li>
                                                    <form method="post" action="{Text::url('leads/status/', $lead['id'])}" class="nux-lead-action-form">
                                                        <input type="hidden" name="csrf_token" value="{$csrf_token}">
                                                        <input type="hidden" name="status" value="surveyed">
                                                        <button type="submit" class="nux-lead-action-btn">
                                                            <i class="ph-bold ph-map-pin" aria-hidden="true"></i> {Lang::T('Mark Surveyed')}
                                                        </button>
                                                    </form>
                                                </li>
                                                {/if}
                                                {if $lead['status'] neq 'installed'}
                                                <li>
                                                    <form method="post" action="{Text::url('leads/convert/', $lead['id'])}" class="nux-lead-action-form"
                                                        onsubmit="return confirm('Convert {$lead['full_name']|escape:'javascript'} into a PHPNuxBill customer?')">
                                                        <input type="hidden" name="csrf_token" value="{$csrf_token}">
                                                        <button type="submit" class="nux-lead-action-btn">
                                                            <i class="ph-bold ph-user-plus" aria-hidden="true"></i> {Lang::T('Convert to Customer')}
                                                        </button>
                                                    </form>
                                                </li>
                                                {/if}
                                                {if $lead['status'] neq 'rejected'}
                                                <li>
                                                    <form method="post" action="{Text::url('leads/status/', $lead['id'])}" class="nux-lead-action-form">
                                                        <input type="hidden" name="csrf_token" value="{$csrf_token}">
                                                        <input type="hidden" name="status" value="rejected">
                                                        <button type="submit" class="nux-lead-action-btn">
                                                            <i class="ph-bold ph-x-circle" aria-hidden="true"></i> {Lang::T('Mark Rejected')}
                                                        </button>
                                                    </form>
                                                </li>
                                                {/if}
                                                {if in_array($_admin['user_type'],['SuperAdmin','Admin'])}
                                                <li role="separator" class="divider" style="margin:4px 0;"></li>
                                                <li>
                                                    <form method="post" action="{Text::url('leads/delete/', $lead['id'])}" class="nux-lead-action-form"
                                                        onsubmit="return confirm('Delete Lead #{$lead['id']}?')">
                                                        <input type="hidden" name="csrf_token" value="{$csrf_token}">
                                                        <button type="submit" class="nux-lead-action-btn is-danger">
                                                            <i class="ph-bold ph-trash" aria-hidden="true"></i> {Lang::T('Delete')}
                                                        </button>
                                                    </form>
                                                </li>
                                                {/if}
                                            </ul>
                                        </div>
                                    </td>
                                </tr>
                            {foreachelse}
                                <tr>
                                    <td colspan="7" class="text-center text-muted" style="padding: 32px 16px;">
                                        <i class="ph-bold ph-user-plus" style="font-size: 24px; display:block; margin-bottom:8px; opacity:.5;" aria-hidden="true"></i>
                                        {Lang::T('No leads found.')}
                                    </td>
                                </tr>
                            {/foreach}
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
        {include file="pagination.tpl"}
    </div>
</div>

{literal}
<script>
(function() {
    var searchInput = document.getElementById('leadSearch');
    var form = document.getElementById('leads-search');
    var timer = null;
    if (searchInput && form) {
        searchInput.addEventListener('input', function() {
            clearTimeout(timer);
            timer = setTimeout(function() { form.submit(); }, 450);
        });
    }
    // Keep row action dropdowns visible inside .table-responsive
    $(document).on('show.bs.dropdown', '.nux-row-actions', function(e) {
        var $btn = $(this).find('.dropdown-toggle');
        var $menu = $(this).find('.dropdown-menu');
        var rect = $btn[0].getBoundingClientRect();
        $menu.css({
            position: 'fixed',
            top: (rect.bottom + 4) + 'px',
            left: 'auto',
            right: Math.max(8, window.innerWidth - rect.right) + 'px',
            zIndex: 1060
        });
    });
})();
</script>
{/literal}

{include file="sections/footer.tpl"}
