<div class="panel panel-primary panel-hovered mb20">
    <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
        <span>{Lang::T('Your Account Information')}</span>
    </div>
    <div class="panel-body" style="padding:0;">
        <table class="table table-hover table-condensed" style="margin-bottom:0;">
            <tr>
                <td class="text-muted" style="width:42%; padding-left:16px;">{Lang::T('Usernames')}</td>
                <td style="padding-right:16px; font-weight:500;">{$_user['username']}</td>
            </tr>
            <tr>
                <td class="text-muted" style="padding-left:16px;">{Lang::T('Password')}</td>
                <td style="padding-right:16px;">
                    <input type="password" value="{$_user['password']}" readonly
                        style="width:100%; border:0; background:transparent; color:inherit; padding:0; outline:none;"
                        onmouseleave="this.type = 'password'" onmouseenter="this.type = 'text'" onclick="this.select()">
                </td>
            </tr>
            <tr>
                <td class="text-muted" style="padding-left:16px;">{Lang::T('Service Type')}</td>
                <td style="padding-right:16px;">
                    {if $_user.service_type == 'Hotspot'}
                        Hotspot
                    {elseif $_user.service_type == 'PPPoE'}
                        PPPoE
                    {elseif $_user.service_type == 'VPN'}
                        VPN
                    {elseif $_user.service_type == 'Others' || $_user.service_type == null}
                        Others
                    {/if}
                </td>
            </tr>
            {if $_c['enable_balance'] == 'yes'}
                <tr>
                    <td class="text-muted" style="padding-left:16px;">{Lang::T('Yours Balances')}</td>
                    <td style="padding-right:16px; font-weight:600;">
                        {Lang::moneyFormat($_user['balance'])}
                        {if $_user['auto_renewal'] == 1}
                            <form method="post" action="{Text::url('home')}" class="pull-right">
                                <input type="hidden" name="home_action" value="renewal">
                                <input type="hidden" name="renewal" value="0">
                                <input type="hidden" name="csrf_token" value="{$csrf_token}">
                                <button type="submit" class="btn btn-success btn-xs" onclick="return confirm('{Lang::T('Disable auto renewal?')}')">{Lang::T('Auto Renewal On')}</button>
                            </form>
                        {else}
                            <form method="post" action="{Text::url('home')}" class="pull-right">
                                <input type="hidden" name="home_action" value="renewal">
                                <input type="hidden" name="renewal" value="1">
                                <input type="hidden" name="csrf_token" value="{$csrf_token}">
                                <button type="submit" class="btn btn-danger btn-xs" onclick="return confirm('{Lang::T('Enable auto renewal?')}')">{Lang::T('Auto Renewal Off')}</button>
                            </form>
                        {/if}
                    </td>
                </tr>
            {/if}
        </table>
    </div>
    {if $abills && count($abills)>0}
        <div class="panel-heading" style="border-top:1px solid var(--border); border-radius:0;">
            <span>{Lang::T('Additional Billing')}</span>
        </div>
        <div class="panel-body" style="padding:0;">
            <table class="table table-hover table-condensed" style="margin-bottom:0;">
                {assign var="total" value=0}
                {foreach $abills as $k => $v}
                    <tr>
                        <td class="text-muted" style="width:42%; padding-left:16px;">{str_replace(' Bill', '', $k)}</td>
                        <td style="padding-right:16px;">
                            {if strpos($v, ':') === false}
                                {Lang::moneyFormat($v)}
                                <sup title="recurring">∞</sup>
                                {assign var="total" value=$v+$total}
                            {else}
                                {assign var="exp" value=explode(':',$v)}
                                {Lang::moneyFormat($exp[0])}
                                <sup title="{$exp[1]} more times">{if $exp[1]==0}{Lang::T('paid off')}{else}{$exp[1]}x{/if}</sup>
                                {if $exp[1]>0}
                                    {assign var="total" value=$exp[0]+$total}
                                {/if}
                            {/if}
                        </td>
                    </tr>
                {/foreach}
                <tr>
                    <td style="padding-left:16px; font-weight:600;">{Lang::T('Total')}</td>
                    <td style="padding-right:16px; font-weight:600;">
                        {if $total==0}
                            {Lang::T('Paid Off')}
                        {else}
                            {Lang::moneyFormat($total)}
                        {/if}
                    </td>
                </tr>
            </table>
        </div>
    {/if}
</div>
