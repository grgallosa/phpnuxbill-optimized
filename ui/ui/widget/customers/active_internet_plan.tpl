{if $_bills}
    {foreach $_bills as $_bill}
        <div class="panel panel-primary panel-hovered mb20">
            <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
                {if $_bill['routers'] != 'radius'}
                    <span>{$_bill['routers']}</span>
                    <span class="pill">
                        {if $_bill['type'] == 'Hotspot'}
                            {if $_c['hotspot_plan']==''}Hotspot Plan{else}{$_c['hotspot_plan']}{/if}
                        {else if $_bill['type'] == 'PPPOE'}
                            {if $_c['pppoe_plan']==''}PPPOE Plan{else}{$_c['pppoe_plan']}{/if}
                        {else if $_bill['type'] == 'VPN'}
                            {if $_c['vpn_plan']==''}VPN Plan{else}{$_c['vpn_plan']}{/if}
                        {/if}
                    </span>
                {else}
                    <span>{if $_c['radius_plan']==''}Radius Plan{else}{$_c['radius_plan']}{/if}</span>
                {/if}
            </div>
            <div class="panel-body" style="padding:0;">
                <table class="table table-hover table-condensed" style="margin-bottom:0;">
                    <tr>
                        <td class="text-muted" style="width:42%; padding-left:16px;">{Lang::T('Package Name')}</td>
                        <td style="padding-right:16px; font-weight:500;">
                            {$_bill['namebp']}
                            {if $_bill['status'] != 'on'}
                                <a class="label label-danger pull-right"
                                    href="{Text::url('order/package')}">{Lang::T('Expired')}</a>
                            {/if}
                        </td>
                    </tr>
                    {if $_c['show_bandwidth_plan'] == 'yes'}
                        <tr>
                            <td class="text-muted" style="padding-left:16px;">{Lang::T('Bandwidth')}</td>
                            <td style="padding-right:16px;">{$_bill['name_bw']}</td>
                        </tr>
                    {/if}
                    <tr>
                        <td class="text-muted" style="padding-left:16px;">{Lang::T('Created On')}</td>
                        <td style="padding-right:16px;">
                            {if $_bill['time'] ne ''}
                                {Lang::dateAndTimeFormat($_bill['recharged_on'],$_bill['recharged_time'])}
                            {/if}
                        </td>
                    </tr>
                    <tr>
                        <td class="text-muted" style="padding-left:16px;">{Lang::T('Expires On')}</td>
                        <td style="padding-right:16px; font-weight:500;">
                            {if $_bill['time'] ne ''}
                                {Lang::dateAndTimeFormat($_bill['expiration'],$_bill['time'])}
                            {/if}
                        </td>
                    </tr>
                    <tr>
                        <td class="text-muted" style="padding-left:16px;">{Lang::T('Type')}</td>
                        <td style="padding-right:16px;">
                            <b>{if $_bill['prepaid'] eq yes}Prepaid{else}Postpaid{/if}</b>
                            {$_bill['plan_type']}
                        </td>
                    </tr>
                    {if $_bill['type'] == 'VPN' && $_bill['routers'] == $vpn['routers']}
                        <tr>
                            <td class="text-muted" style="padding-left:16px;">{Lang::T('Public IP')}</td>
                            <td style="padding-right:16px;">{$vpn['public_ip']} / {$vpn['port_name']}</td>
                        </tr>
                        <tr>
                            <td class="text-muted" style="padding-left:16px;">{Lang::T('Private IP')}</td>
                            <td style="padding-right:16px;">{$_user['pppoe_ip']}</td>
                        </tr>
                        {foreach $cf as $tcf}
                            {if $tcf['field_name'] == 'Winbox' or $tcf['field_name'] == 'Api' or $tcf['field_name'] == 'Web'}
                                <tr>
                                    <td class="text-muted" style="padding-left:16px;">{$tcf['field_name']} - Port</td>
                                    <td style="padding-right:16px;"><a href="http://{$vpn['public_ip']}:{$tcf['field_value']}"
                                            target="_blank">{$tcf['field_value']}</a></td>
                                </tr>
                            {/if}
                        {/foreach}
                    {/if}
                    {if $nux_ip neq ''}
                        <tr>
                            <td class="text-muted" style="padding-left:16px;">{Lang::T('Current IP')}</td>
                            <td style="padding-right:16px;">{$nux_ip}</td>
                        </tr>
                    {/if}
                    {if $nux_mac neq ''}
                        <tr>
                            <td class="text-muted" style="padding-left:16px;">{Lang::T('Current MAC')}</td>
                            <td style="padding-right:16px;">{$nux_mac}</td>
                        </tr>
                    {/if}
                    {if $_bill['type'] == 'Hotspot' && $_bill['status'] == 'on' && $_bill['routers'] != 'radius' && $_c['hs_auth_method'] != 'hchap'}
                        <tr>
                            <td class="text-muted" style="padding-left:16px;">{Lang::T('Login Status')}</td>
                            <td style="padding-right:16px;" id="login_status_{$_bill['id']}">
                                <img src="{$app_url}/ui/ui/images/loading.gif">
                            </td>
                        </tr>
                    {/if}
                    {if $_bill['type'] == 'Hotspot' && $_bill['status'] == 'on' && $_c['hs_auth_method'] == 'hchap'}
                        <tr>
                            <td class="text-muted" style="padding-left:16px;">{Lang::T('Login Status')}</td>
                            <td style="padding-right:16px;">
                                {if $logged == '1'}
                                    <a href="http://{$hostname}/status" class="btn btn-success btn-sm btn-block">
                                        {Lang::T('You are Online, Check Status')}</a>
                                {else}
                                    <a href="{Text::url('home&mikrotik=login')}"
                                        onclick="return ask(this, '{Lang::T('Connect to Internet')}')"
                                        class="btn btn-danger btn-sm btn-block">{Lang::T('Not Online, Login now?')}</a>
                                {/if}
                            </td>
                        </tr>
                    {/if}
                </table>
            </div>
            <div class="panel-footer nux-card-footer" style="display:flex; align-items:center; justify-content:space-between; gap:8px;">
                <div>
                    {if $_bill['status'] == 'on' && $_bill['prepaid'] != 'YES'}
                        <form method="post" action="{Text::url('home')}" class="inline-block">
                            <input type="hidden" name="home_action" value="deactivate">
                            <input type="hidden" name="deactivate" value="{$_bill['id']}">
                            <input type="hidden" name="csrf_token" value="{$csrf_token}">
                            <button type="submit" onclick="return confirm('{Lang::T('Deactivate')}?')" class="btn btn-danger btn-sm" title="{Lang::T('Deactivate')}">
                                <i class="ph-bold ph-trash" aria-hidden="true"></i> {Lang::T('Deactivate')}
                            </button>
                        </form>
                    {/if}
                </div>
                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                    {if $_bill['status'] != 'on' && $_bill['prepaid'] != 'yes' && $_c['extend_expired']}
                        <form method="post" action="{Text::url('home')}" class="inline-block">
                            <input type="hidden" name="home_action" value="extend">
                            <input type="hidden" name="extend" value="{$_bill['id']}">
                            <input type="hidden" name="stoken" value="{App::getToken()}">
                            <input type="hidden" name="csrf_token" value="{$csrf_token}">
                            <button type="submit" class="btn btn-default btn-sm" onclick="return confirm('{Text::toHex($_c['extend_confirmation'])}')">{Lang::T('Extend')}</button>
                        </form>
                    {/if}
                    <form method="post" action="{Text::url('home')}" class="inline-block">
                        <input type="hidden" name="home_action" value="sync">
                        <input type="hidden" name="sync" value="{$_bill['id']}">
                        <input type="hidden" name="csrf_token" value="{$csrf_token}">
                        <button type="submit" class="btn btn-default btn-sm" onclick="return confirm('{Lang::T('Sync account if you failed login to internet')}?')" data-toggle="tooltip" data-placement="top" title="{Lang::T('Sync account if you failed login to internet')}">
                            <i class="ph-bold ph-arrows-clockwise" aria-hidden="true"></i> {Lang::T('Sync')}
                        </button>
                    </form>
                    <a class="btn btn-primary btn-sm" style="color:#fff;"
                        href="{Text::url('home&recharge=', $_bill['id'], '&stoken=', App::getToken())}"
                        onclick="return ask(this, '{Lang::T('Recharge')}?')">
                        <i class="ph-bold ph-arrow-clockwise" aria-hidden="true"></i> {Lang::T('Recharge')}
                    </a>
                </div>
            </div>
        </div>
    {/foreach}
    {foreach $_bills as $_bill}
        {if $_bill['type'] == 'Hotspot' && $_bill['status'] == 'on' && $_c['hs_auth_method'] != 'hchap'}
            <script>
                setTimeout(() => {
                    $.ajax({
                        url: "{Text::url('autoload_user/isLogin/')}{$_bill['id']}",
                        cache: false,
                        success: function(msg) {
                            $("#login_status_{$_bill['id']}").html(msg);
                        }
                    });
                }, 2000);
            </script>
        {/if}
    {/foreach}
{/if}
