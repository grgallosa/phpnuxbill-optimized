{if $unpaid }
    <div class="panel panel-danger panel-hovered mb20">
        <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
            <span>{Lang::T('Unpaid Order')}</span>
        </div>
        <div class="panel-body" style="padding:0;">
            <table class="table table-hover table-condensed" style="margin-bottom:0;">
                <tbody>
                    <tr>
                        <td class="text-muted" style="width:42%; padding-left:16px;">{Lang::T('expired')}</td>
                        <td style="padding-right:16px;">{Lang::dateTimeFormat($unpaid['expired_date'])}</td>
                    </tr>
                    <tr>
                        <td class="text-muted" style="padding-left:16px;">{Lang::T('Package Name')}</td>
                        <td style="padding-right:16px;">{$unpaid['plan_name']}</td>
                    </tr>
                    <tr>
                        <td class="text-muted" style="padding-left:16px;">{Lang::T('Package Price')}</td>
                        <td style="padding-right:16px;">{$unpaid['price']}</td>
                    </tr>
                    <tr>
                        <td class="text-muted" style="padding-left:16px;">{Lang::T('Routers')}</td>
                        <td style="padding-right:16px;">{$unpaid['routers']}</td>
                    </tr>
                </tbody>
            </table>
        </div>
        <div class="panel-footer nux-card-footer" style="display:flex; align-items:center; justify-content:flex-end; gap:8px;">
            <a href="{Text::url('order/view/', $unpaid['id'], '/cancel')}" class="btn btn-danger btn-sm"
                onclick="return ask(this, '{Lang::T('Cancel it?')}')">
                <i class="ph-bold ph-trash" aria-hidden="true"></i> {Lang::T('Cancel')}
            </a>
            <a class="btn btn-primary btn-sm" style="color:#fff;" href="{Text::url('order/view/',$unpaid['id'])}">
                <i class="ph-bold ph-credit-card" aria-hidden="true"></i> {Lang::T('PAY NOW')}
            </a>
        </div>
    </div>
{/if}
