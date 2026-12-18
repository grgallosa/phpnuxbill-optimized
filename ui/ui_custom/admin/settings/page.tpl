{include file="sections/header.tpl"}

<form id="formpages" method="post" role="form" action="{Text::url('')}pages/{$PageFile}-post">
    <div class="row">
        <div class="{if $action=='Voucher'}col-md-8{else}col-md-12{/if}">
            <div class="panel mb20 panel-primary panel-hovered">
                <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
                    <span>{$pageHeader}</span>
                    {if $action!='Voucher'}
                        <a class="btn btn-default btn-sm" title="{Lang::T('Reset File')}"
                            href="{Text::url('')}pages/{$PageFile}-reset"
                            onclick="return ask(this, '{Lang::T('Reset File?')}')" >
                            <i class="ph-bold ph-arrows-clockwise" aria-hidden="true"></i> {Lang::T('Reset')}
                        </a>
                    {/if}
                </div>
                <div class="panel-body" style="padding: 0;">
                    <textarea name="html" id="summernote">{$htmls}</textarea>
                </div>
                {if $writeable}
                    <div class="panel-footer nux-card-footer">
                        {if $action=='Voucher'}
                            <div class="form-group" style="margin-bottom: 12px;">
                                <label style="font-weight: 500; cursor: pointer; display: inline-flex; align-items: center; gap: 6px; margin-bottom: 8px;">
                                    <input type="checkbox" name="template_save" value="yes"> {Lang::T('Save as template')}
                                </label>
                                <div class="input-group">
                                    <span class="input-group-addon" id="basic-addon3">{Lang::T('Template Name')}</span>
                                    <input type="text" class="form-control" id="template_name" name="template_name"
                                        placeholder="{Lang::T('Optional template name')}">
                                </div>
                            </div>
                        {/if}
                        <div style="display:flex; flex-wrap:wrap; align-items:center; gap:10px;">
                            <button type="submit" class="btn btn-primary">
                                <i class="ph-bold ph-floppy-disk" aria-hidden="true"></i> {Lang::T('Save')}
                            </button>
                            <input type="text" class="form-control" style="flex:1 1 240px; min-width:180px;"
                                onclick="this.select()" readonly value="{$app_url}/{$PAGES_PATH}/{$PageFile}.html"
                                title="{Lang::T('Public URL')}">
                        </div>
                        <p class="help-block" style="margin: 8px 0 0;">
                            {Lang::T('Sometimes you need to refresh 3 times until content change')}
                        </p>
                    </div>
                {else}
                    <div class="panel-footer nux-card-footer">
                        <span class="text-danger">
                            {Lang::T("Failed to save page, make sure i can write to folder pages, <i>chmod 664 pages/*.html<i>")}
                        </span>
                    </div>
                {/if}
                {if $PageFile=='Voucher'}
                    <div class="panel-footer">
                        <p class="help-block" style="margin: 0; line-height: 1.7;">
                            <code>[[company_name]]</code> {Lang::T('Your Company Name at Settings')} &bull;
                            <code>[[price]]</code> {Lang::T('Package Price')} &bull;
                            <code>[[voucher_code]]</code> {Lang::T('Voucher Code')} &bull;
                            <code>[[plan]]</code> {Lang::T('Voucher Package')} &bull;
                            <code>[[counter]]</code> {Lang::T('Counter')}
                        </p>
                    </div>
                {/if}
            </div>
        </div>
        {if $action=='Voucher'}
            <div class="col-md-4">
                {foreach $vouchers as $v}
                    {if is_file("$PAGES_PATH/vouchers/$v")}
                        <div class="panel mb20 panel-primary panel-hovered" style="cursor: pointer;" onclick="selectTemplate(this)">
                            <div class="panel-heading">{str_replace(".html", '', $v)}</div>
                            <div class="panel-body">{include file="$PAGES_PATH/vouchers/$v"}</div>
                        </div>
                    {/if}
                {/foreach}
            </div>
        {/if}
    </div>
</form>
{literal}
    <script type="text/javascript">
        document.addEventListener("DOMContentLoaded", function() {
            $('#summernote').summernote({
                height: 320
            });
        });

        function selectTemplate(f) {
            let children = f.children;
            $('#template_name').val(children[0].innerHTML);
            $('#summernote').summernote('code', children[1].innerHTML);
            window.scrollTo(0, 0);
        }
    </script>
{/literal}

{include file="sections/footer.tpl"}
