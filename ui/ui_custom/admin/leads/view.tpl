{include file="sections/header.tpl"}

{assign var="pMeta" value=$plan_catalog[$lead['plan_slug']]|default:null}

<a href="{Text::url('leads/list')}" class="nux-cust-back">
    <i class="ph-bold ph-arrow-left" aria-hidden="true"></i> {Lang::T('Back to Leads')}
</a>

<div class="nux-cust-banner">
    <div class="nux-cust-identity">
        <div style="width:48px; height:48px; border-radius:999px; background:var(--bg-3); border:1px solid var(--border); display:flex; align-items:center; justify-content:center; flex-shrink:0;">
            <i class="ph-bold ph-user-plus" style="font-size:20px; color:var(--text-2);" aria-hidden="true"></i>
        </div>
        <div>
            <div class="nux-cust-title">
                <span>{$lead['full_name']|escape:'html'}</span>
                {if $lead['status'] eq 'installed'}<span class="pill pill-success">{Lang::T('Installed')}</span>
                {elseif $lead['status'] eq 'surveyed'}<span class="pill pill-info">{Lang::T('Surveyed')}</span>
                {elseif $lead['status'] eq 'rejected'}<span class="pill pill-danger">{Lang::T('Rejected')}</span>
                {else}<span class="pill pill-warning">{Lang::T('Pending')}</span>{/if}
            </div>
            <div class="nux-cust-sub">
                <span><i class="ph-bold ph-hash" aria-hidden="true"></i> Ref #{$lead['id']}</span>
                <span><i class="ph-bold ph-clock" aria-hidden="true"></i> {Lang::dateTimeFormat($lead['created_at'])}</span>
            </div>
        </div>
    </div>

    <div class="nux-cust-meta">
        <div class="nux-cust-meta-item">
            <span class="nux-kv-label">{Lang::T('Requested Plan')}</span>
            <span class="nux-kv-value">{if $pMeta}{$pMeta['name']} ({$pMeta['speed']}){else}{$lead['plan_slug']|escape:'html'}{/if}</span>
        </div>
        <div class="nux-cust-meta-item">
            <span class="nux-kv-label">{Lang::T('Barangay')}</span>
            <span class="nux-kv-value">{$lead['barangay']|escape:'html'}</span>
        </div>
        <div class="nux-cust-meta-item">
            <span class="nux-kv-label">{Lang::T('Email')}</span>
            <span class="nux-kv-value">{$lead['email']|escape:'html'}</span>
        </div>
    </div>

    <div class="nux-cust-actions" style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
        {if $matched_customer}
            <a href="{Text::url('customers/view/', $matched_customer['id'])}" class="btn btn-default btn-sm">
                <i class="ph-bold ph-user" aria-hidden="true"></i> {Lang::T('View Customer')}
            </a>
        {else}
            <form method="post" action="{Text::url('leads/convert/', $lead['id'])}" style="margin:0;"
                onsubmit="return confirm('Convert {$lead['full_name']|escape:'javascript'} into a PHPNuxBill customer?')">
                <input type="hidden" name="csrf_token" value="{$csrf_token}">
                <button type="submit" class="btn btn-primary btn-sm">
                    <i class="ph-bold ph-user-plus" aria-hidden="true"></i> {Lang::T('Convert to Customer')}
                </button>
            </form>
        {/if}

        <form method="post" action="{Text::url('leads/status/', $lead['id'])}" style="margin:0; display:inline-flex; gap:6px; align-items:center;">
            <input type="hidden" name="csrf_token" value="{$csrf_token}">
            <input type="hidden" name="return_to" value="view">
            <select name="status" class="form-control input-sm" style="width:auto; height:32px;" onchange="this.form.submit()" aria-label="{Lang::T('Update Status')}">
                {foreach $statuses as $st}
                <option value="{$st}" {if $lead['status'] eq $st}selected{/if}>{$st|ucfirst}</option>
                {/foreach}
            </select>
        </form>

        {if in_array($_admin['user_type'],['SuperAdmin','Admin'])}
        <form method="post" action="{Text::url('leads/delete/', $lead['id'])}" style="margin:0;"
            onsubmit="return confirm('Delete Lead #{$lead['id']}?')">
            <input type="hidden" name="csrf_token" value="{$csrf_token}">
            <button type="submit" class="btn btn-danger btn-sm" title="{Lang::T('Delete')}">
                <i class="ph-bold ph-trash" aria-hidden="true"></i>
            </button>
        </form>
        {/if}
    </div>
</div>

<div class="nux-cust-grid">
    <div class="nux-cust-card">
        <div class="nux-cust-card-head">
            <h3><i class="ph-bold ph-user" aria-hidden="true"></i> {Lang::T('Applicant Details')}</h3>
        </div>
        <div class="nux-cust-card-body">
            <div class="nux-kv-grid">
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('Full Name')}</span>
                    <span class="nux-kv-value">{$lead['full_name']|escape:'html'}</span>
                </div>
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('Email')}</span>
                    <span class="nux-kv-value"><a href="mailto:{$lead['email']|escape:'url'}">{$lead['email']|escape:'html'}</a></span>
                </div>
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('Phone Number')}</span>
                    <span class="nux-kv-value">{if $lead['phone'] neq ''}{$lead['phone']|escape:'html'}{else}&mdash;{/if}</span>
                </div>
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('Plan')}</span>
                    <span class="nux-kv-value">{if $pMeta}{$pMeta['label']}{else}{$lead['plan_slug']|escape:'html'}{/if}</span>
                </div>
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('Preferred Schedule')}</span>
                    <span class="nux-kv-value">{$lead['install_slot']|escape:'html'}</span>
                </div>
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('IP Address')}</span>
                    <span class="nux-kv-value text-muted">{$lead['ip_address']|escape:'html'}</span>
                </div>
                {if $lead['referral_note'] neq ''}
                <div class="nux-kv-item" style="grid-column: 1 / -1;">
                    <span class="nux-kv-label">{Lang::T('Referral / Notes')}</span>
                    <span class="nux-kv-value">{$lead['referral_note']|escape:'html'|nl2br}</span>
                </div>
                {/if}
            </div>
        </div>
    </div>

    <div class="nux-cust-card">
        <div class="nux-cust-card-head" style="display:flex; align-items:center; justify-content:space-between; gap:8px;">
            <h3><i class="ph-bold ph-map-pin" aria-hidden="true"></i> {Lang::T('Location & House Pin')}</h3>
            <a href="https://www.google.com/maps/dir//{$lead['latitude']|escape:'url'},{$lead['longitude']|escape:'url'}" target="_blank" rel="noopener noreferrer" class="btn btn-default btn-xs">
                <i class="ph-bold ph-navigation-arrow" aria-hidden="true"></i> {Lang::T('Google Maps')}
            </a>
        </div>
        <div class="nux-cust-card-body">
            <div class="nux-kv-grid" style="margin-bottom:14px;">
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('Barangay')}</span>
                    <span class="nux-kv-value">{$lead['barangay']|escape:'html'}</span>
                </div>
                <div class="nux-kv-item">
                    <span class="nux-kv-label">{Lang::T('Coordinates')}</span>
                    <span class="nux-kv-value" style="font-family:monospace; font-size:12.5px;">{$lead['latitude']|escape:'html'}, {$lead['longitude']|escape:'html'}</span>
                </div>
                <div class="nux-kv-item" style="grid-column: 1 / -1;">
                    <span class="nux-kv-label">{Lang::T('Landmark / Details')}</span>
                    <span class="nux-kv-value">{if $lead['landmark'] neq ''}{$lead['landmark']|escape:'html'}{else}&mdash;{/if}</span>
                </div>
            </div>
            <div id="leadMap" style="width:100%; height:280px; border-radius:var(--radius-md); overflow:hidden; border:1px solid var(--border);"></div>
        </div>
    </div>
</div>

{literal}
<script>
document.addEventListener('DOMContentLoaded', function() {
    if (typeof CuarteroMap === 'undefined') return;
    var lat = {/literal}{$lead['latitude']|floatval}{literal};
    var lng = {/literal}{$lead['longitude']|floatval}{literal};
    var label = {/literal}{$lead['full_name']|json_encode}{literal};
    var barangay = {/literal}{$lead['barangay']|json_encode}{literal};
    function escHtml(v) {
        return String(v === null || v === undefined ? '' : v)
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
    }
    CuarteroMap.create('leadMap', {
        mode: 'view',
        fitBounds: false,
        center: [lat, lng],
        zoom: 16,
        markers: [{
            coords: [lat, lng],
            label: label,
            color: 'var(--blue)',
            popupHtml: '<strong>' + escHtml(label) + '</strong><br>' + escHtml(barangay)
        }]
    });
});
</script>
{/literal}

{include file="sections/footer.tpl"}
