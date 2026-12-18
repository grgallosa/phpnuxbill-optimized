{include file="sections/header.tpl"}

<div class="row">
    <div class="col-sm-7">
        <div class="panel panel-primary">
            <div class="panel-heading">{Lang::T('Backup Database')}</div>
            <form method="post" action="{Text::url('')}settings/dbbackup">
                <input type="hidden" name="csrf_token" value="{$csrf_token}">
                <div class="table-responsive">
                    <table class="table table-hover table-condensed">
                        <thead>
                            <tr>
                                <th width="55%">{Lang::T('Table Name')}</th>
                                <th>{Lang::T('Rows')}</th>
                                <th class="text-center">{Lang::T('Choose')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $tables as $tbl}
                                <tr>
                                    <td>{$tbl['name']}</td>
                                    <td>{$tbl['rows']}</td>
                                    <td class="text-center"><input type="checkbox" checked name="tables[]" value="{$tbl['name']}"></td>
                                </tr>
                            {/foreach}
                        </tbody>
                    </table>
                </div>
                <div class="panel-footer nux-card-footer" style="display:flex; flex-wrap:wrap; align-items:center; justify-content:space-between; gap:10px;">
                    <span class="help-block" style="margin:0;">{Lang::T("Don't select logs if it failed")}</span>
                    <button type="submit" class="btn btn-primary" aria-label="Download Backup Database">
                        <i class="ph-bold ph-download-simple"></i> {Lang::T('Download Backup Database')}
                    </button>
                </div>
            </form>
        </div>
    </div>
    <div class="col-sm-5">
        <div class="panel panel-primary">
            <div class="panel-heading">{Lang::T('Restore Database')}</div>
            <form method="post" action="{Text::url('')}settings/dbrestore" enctype="multipart/form-data">
                <input type="hidden" name="csrf_token" value="{$csrf_token}">
                <div class="panel-body">
                    <div class="form-group" style="margin-bottom: 12px;">
                        <label class="control-label">{Lang::T('Backup File (JSON)')}</label>
                        <input type="file" class="form-control" name="json" accept="application/json" style="height:auto; padding:6px;">
                    </div>
                    <button type="submit" class="btn btn-primary" aria-label="Restore Database">
                        <i class="ph-bold ph-upload-simple"></i> {Lang::T('Restore Database')}
                    </button>
                </div>
            </form>
            <div class="panel-footer nux-card-footer">
                <p class="help-block" style="margin:0;">{Lang::T('Restoring the database will clean up data and then restore all the data.')}</p>
            </div>
        </div>
    </div>
</div>

{include file="sections/footer.tpl"}
