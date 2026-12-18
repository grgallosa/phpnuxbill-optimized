<div class="panel panel-primary panel-hovered mb20">
    <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
        <span>{Lang::T('Announcement')}</span>
    </div>
    <div class="panel-body">
        {$Announcement_Customer = "{$PAGES_PATH}/Announcement_Customer.html"}
        {if file_exists($Announcement_Customer)}
            {include file=$Announcement_Customer}
        {/if}
    </div>
</div>
