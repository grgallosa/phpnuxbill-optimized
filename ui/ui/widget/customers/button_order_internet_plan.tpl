<div class="mb20">
    {if $_c['payment_gateway'] != 'none' or $_c['payment_gateway'] == '' }
        <a href="{Text::url('order/package')}" class="btn btn-primary btn-block" style="color:#fff;">
            <i class="ph-bold ph-shopping-cart" aria-hidden="true"></i>
            {Lang::T('Order Package')}
        </a>
    {/if}
</div>
