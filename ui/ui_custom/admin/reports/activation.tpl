{include file="sections/header.tpl"}

<div class="row">
    <div class="col-sm-12">
        <div class="panel panel-hovered mb20 panel-primary">
            <div class="panel-heading">
                <span>{Lang::T('Activity Log')}</span>
            </div>
            <div class="panel-body" style="padding: 0;">
                <form id="site-search" method="post" action="{Text::url('')}reports/activation">
                    <div class="nux-toolbar">
                        <div class="nux-field" style="flex: 1 1 240px; min-width: 180px;">
                            <label for="activationSearch">{Lang::T('Search')}</label>
                            <div class="nux-search">
                                <i class="ph-bold ph-magnifying-glass search-icon"></i>
                                <input type="text" id="activationSearch" name="q" class="form-control"
                                    value="{$q|escape:'html'}" placeholder="{Lang::T('Invoice')}...">
                            </div>
                        </div>
                        {if $q neq ''}
                            <div class="nux-toolbar-actions">
                                <a class="btn btn-default" href="{Text::url('')}reports/activation">{Lang::T('Reset')}</a>
                            </div>
                        {/if}
                    </div>
                </form>

                <div class="table-responsive">
                    <table id="datatable" class="table table-hover table-condensed">
                        <thead>
                            <tr>
                                <th>{Lang::T('Invoice')}</th>
                                <th>{Lang::T('Username')}</th>
                                <th>{Lang::T('Fullname')}</th>
                                <th>{Lang::T('Plan Name')}</th>
                                <th>{Lang::T('Plan Price')}</th>
                                <th>{Lang::T('Type')}</th>
                                <th>{Lang::T('Created On')}</th>
                                <th>{Lang::T('Expires On')}</th>
                                <th>{Lang::T('Method')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $activation as $ds}
                                <tr>
                                    <td><a href="{Text::url('')}plan/view/{$ds['id']}">{$ds['invoice']}</a></td>
                                    <td><a href="{Text::url('')}customers/viewu/{$ds['username']}">{$ds['username']}</a></td>
                                    <td>{if $ds['fullname'] neq ''}{$ds['fullname']|escape:'html'}{else}&mdash;{/if}</td>
                                    <td>{$ds['plan_name']}</td>
                                    <td>{Lang::moneyFormat($ds['price'])}</td>
                                    <td>{$ds['type']}</td>
                                    <td class="text-success">
                                        {Lang::dateAndTimeFormat($ds['recharged_on'],$ds['recharged_time'])}
                                    </td>
                                    <td class="text-danger">{Lang::dateAndTimeFormat($ds['expiration'],$ds['time'])}</td>
                                    <td>{$ds['method']}</td>
                                </tr>
                            {foreachelse}
                                <tr>
                                    <td colspan="9">
                                        <div class="nux-empty">
                                            <i class="ph-bold ph-clipboard-text"></i>
                                            <strong>{Lang::T('No activation history found')}</strong>
                                            <span>{Lang::T('Try a different invoice search.')}</span>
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

{include file="sections/footer.tpl"}
