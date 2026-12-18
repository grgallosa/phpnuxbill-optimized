{include file="sections/header.tpl"}

<a href="{Text::url('customers/list')}" class="nux-cust-back">
    <i class="ph-bold ph-arrow-left" aria-hidden="true"></i> {Lang::T('Back to Customers')}
</a>

<form class="nux-stack-form" enctype="multipart/form-data" method="post" role="form"
    action="{Text::url('customers/edit-post')}">
    <input type="hidden" name="csrf_token" value="{$csrf_token}">
    <input type="hidden" name="id" value="{$d['id']}">
    <input type="hidden" name="city" value="{$d['city']|escape:'html'}">
    <input type="hidden" name="district" value="{$d['district']|escape:'html'}">
    <input type="hidden" name="state" value="{$d['state']|escape:'html'}">
    <input type="hidden" name="zip" value="{$d['zip']|escape:'html'}">

    {* Top Profile Header Banner *}
    <div class="nux-cust-banner">
        <div class="nux-cust-identity">
            <label class="nux-avatar-upload" for="customerPhotoInput" title="{Lang::T('Change photo')}">
                <img src="{$app_url}/{$UPLOAD_PATH}{if $d['photo'] == '/user.default.jpg' || $d['photo'] == 'user.default.jpg' || $d['photo'] == ''}/admin.default.png{else}{$d['photo']}.thumb.jpg{/if}"
                    onerror="this.src='{$app_url}/{$UPLOAD_PATH}/admin.default.png'"
                    class="img-circle nux-profile-avatar" alt="Photo">
                <span class="nux-avatar-overlay"><i class="ph-bold ph-camera" aria-hidden="true"></i></span>
                <span class="nux-avatar-badge"><i class="ph-bold ph-camera" aria-hidden="true"></i></span>
            </label>
            <input type="file" id="customerPhotoInput" class="nux-avatar-input" name="photo" accept="image/*">
            <div>
                <div class="nux-cust-title">
                    <span>{$d['fullname']|escape:'html'}</span>
                    {if $d['status'] eq 'Active'}<span class="pill pill-success">{Lang::T($d['status'])}</span>
                    {elseif $d['status'] eq 'Inactive' || $d['status'] eq 'Limited'}<span class="pill pill-warning">{Lang::T($d['status'])}</span>
                    {else}<span class="pill pill-danger">{Lang::T($d['status'])}</span>{/if}
                </div>
                <div class="nux-cust-sub">
                    <label style="font-weight:400; margin:0; cursor:pointer;" title="Not always Working">
                        <input type="checkbox" checked name="faceDetect" value="yes"> {Lang::T("Face Detection")}
                    </label>
                    {if $d['photo'] neq '/user.default.jpg'}
                        <a href="#" onclick="return deletePhoto({$d['id']})">{Lang::T('Remove photo')}</a>
                    {/if}
                </div>
            </div>
        </div>
        <div class="nux-cust-actions">
            <button class="btn btn-primary"
                onclick="return ask(this, '{Lang::T("Continue the Customer Data change process?")}')"
                type="submit">{Lang::T('Save Changes')}</button>
            <a href="{Text::url('customers/list')}" class="btn btn-danger">{Lang::T('Cancel')}</a>
        </div>
    </div>

    {* Modular 2-Column Cards *}
    <div class="nux-cust-grid">
        {* Card 1: Client Details *}
        <div class="nux-cust-card">
            <div class="nux-cust-card-head">
                <h3><i class="ph-bold ph-user" aria-hidden="true"></i> {Lang::T('Client Details')}</h3>
            </div>
            <div class="nux-cust-card-body">
                <div class="nux-kv-grid">
                    <div class="form-group">
                        <label class="control-label" for="username">{Lang::T('Usernames')}</label>
                        <input type="text" class="form-control" id="username" name="username" value="{$d['username']}" required
                            placeholder="{if $_c['country_code_phone']!= ''}{$_c['country_code_phone']} {Lang::T('Phone Number')}{else}{Lang::T('Usernames')}{/if}">
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="fullname">{Lang::T('Full Name')}</label>
                        <input type="text" class="form-control" id="fullname" name="fullname"
                            value="{$d['fullname']|escape:'html'}">
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="email">{Lang::T('Email')}</label>
                        <input type="email" class="form-control" id="email" name="email" value="{$d['email']}">
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="phonenumber">{Lang::T('Phone Number')}</label>
                        <input type="text" class="form-control" id="phonenumber" name="phonenumber" value="{$d['phonenumber']}"
                            placeholder="{if $_c['country_code_phone']!= ''}+{$_c['country_code_phone']} {/if}{Lang::T('Phone Number')}">
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="account_type">{Lang::T('Account Type')}</label>
                        <select class="form-control" id="account_type" name="account_type">
                            <option value="Personal" {if $d['account_type'] eq 'Personal'}selected{/if}>{Lang::T("Personal")}</option>
                            <option value="Business" {if $d['account_type'] eq 'Business'}selected{/if}>{Lang::T("Business")}</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="status">{Lang::T('Status')}</label>
                        <select class="form-control" id="status" name="status">
                            {foreach $statuses as $status}
                                <option value="{$status}" {if $d['status'] eq $status}selected{/if}>{Lang::T($status)}</option>
                            {/foreach}
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="password">{Lang::T('Password')}</label>
                        <input type="password" autocomplete="off" class="form-control" id="password" name="password"
                            onmouseleave="this.type = 'password'" onmouseenter="this.type = 'text'"
                            value="{$d['password']}">
                        <p class="help-block" style="margin: 4px 0 0;">{Lang::T('Keep Blank to do not change Password')}</p>
                    </div>
                </div>
                <p class="help-block" style="margin: 12px 0 0;">
                    {Lang::T('Banned')}: {Lang::T('Customer cannot login again')}.<br>
                    {Lang::T('Disabled')}: {Lang::T('Customer can login but cannot buy internet package, Admin cannot recharge customer')}.<br>
                    {Lang::T("Don't forget to deactivate all active package too")}.
                </p>
            </div>
        </div>

        {* Card 2: Location *}
        <div class="nux-cust-card">
            <div class="nux-cust-card-head">
                <h3><i class="ph-bold ph-map-pin" aria-hidden="true"></i> {Lang::T('Location')}</h3>
            </div>
            <div class="nux-cust-card-body">
                <div class="form-group">
                    <label class="control-label" for="address">{Lang::T('Home Address')}</label>
                    <textarea name="address" id="address" class="form-control" rows="2">{$d['address']}</textarea>
                </div>
                <div class="form-group">
                    <label class="control-label" for="coordinates">{Lang::T('Coordinates')}</label>
                    <input name="coordinates" id="coordinates" class="form-control" value="{$d['coordinates']}"
                        placeholder="6.465422, 3.406448" style="margin-bottom:10px;">
                    <div id="map" style="width: 100%; height: 220px; min-height: 150px; border-radius: var(--radius-sm);"></div>
                </div>
            </div>
        </div>

        {* Card 3: Connection Type & PPPoE *}
        <div class="nux-cust-card">
            <div class="nux-cust-card-head">
                <h3><i class="ph-bold ph-network" aria-hidden="true"></i> {Lang::T('Connection Type')} &amp; PPPoE</h3>
            </div>
            <div class="nux-cust-card-body">
                <div class="nux-kv-grid">
                    <div class="form-group">
                        <label class="control-label" for="service_type">{Lang::T('Service Type')}</label>
                        <select class="form-control" id="service_type" name="service_type">
                            <option value="Hotspot" {if $d['service_type'] eq 'Hotspot'}selected{/if}>Hotspot</option>
                            <option value="PPPoE" {if $d['service_type'] eq 'PPPoE'}selected{/if}>PPPoE</option>
                            <option value="VPN" {if $d['service_type'] eq 'VPN'}selected{/if}>VPN</option>
                            <option value="Others" {if $d['service_type'] eq 'Others'}selected{/if}>{Lang::T("Other")}</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="pppoe_username">PPPoE {Lang::T('Usernames')} <span class="label label-danger" id="warning_username"></span></label>
                        <input type="username" class="form-control" id="pppoe_username" name="pppoe_username"
                            onkeyup="checkUsername(this, {$d['id']})" value="{$d['pppoe_username']}">
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="pppoe_password">PPPoE {Lang::T('Password')}</label>
                        <input type="password" class="form-control" id="pppoe_password" name="pppoe_password"
                            value="{$d['pppoe_password']}" onmouseleave="this.type = 'password'"
                            onmouseenter="this.type = 'text'">
                    </div>
                    <div class="form-group">
                        <label class="control-label" for="pppoe_ip">Remote IP <span class="label label-danger" id="warning_ip"></span></label>
                        <input type="text" class="form-control" id="pppoe_ip" name="pppoe_ip"
                            onkeyup="checkIP(this, {$d['id']})" value="{$d['pppoe_ip']}">
                    </div>
                </div>
                <p class="help-block" style="margin: 12px 0 0;">
                    {Lang::T('User Cannot change this, only admin. if it Empty it will use Customer Credentials')}
                </p>
            </div>
        </div>

        {* Card 4: Attributes *}
        <div class="nux-cust-card">
            <div class="nux-cust-card-head">
                <h3><i class="ph-bold ph-list-checks" aria-hidden="true"></i> {Lang::T('Attributes')}</h3>
            </div>
            <div class="nux-cust-card-body">
                {if $customFields}
                    {foreach $customFields as $customField}
                        <div class="form-group" style="display:flex; align-items:center; gap:8px;">
                            <label class="control-label" style="min-width:90px; margin:0;" for="{$customField.field_name}">{$customField.field_name}</label>
                            <input class="form-control" style="flex:1;" type="text" name="custom_fields[{$customField.field_name}]"
                                id="{$customField.field_name}" value="{$customField.field_value}">
                            <label style="margin:0; white-space:nowrap; font-weight:400; font-size:12px; color:var(--text-2);">
                                <input type="checkbox" name="delete_custom_fields[]" value="{$customField.field_name}">
                                {Lang::T('Delete')}
                            </label>
                        </div>
                    {/foreach}
                {else}
                    <p style="font-size:12.5px; color:var(--text-3); margin:0 0 10px;">{Lang::T('No custom attributes yet.')}</p>
                {/if}
                <div id="custom-fields-container"></div>
            </div>
            <div class="nux-cust-card-foot">
                <button class="btn btn-default btn-block" type="button" id="add-custom-field">
                    <i class="ph-bold ph-plus"></i> {Lang::T('Add')}
                </button>
            </div>
        </div>
    </div>
</form>

{literal}
<script type="text/javascript">
    document.addEventListener("DOMContentLoaded", function() {
        var photoInput = document.getElementById('customerPhotoInput');
        if (photoInput) {
            photoInput.addEventListener('change', function() {
                if (this.files && this.files[0]) {
                    var reader = new FileReader();
                    reader.onload = function(e) {
                        var img = document.querySelector('.nux-profile-avatar');
                        if (img) img.src = e.target.result;
                    };
                    reader.readAsDataURL(this.files[0]);
                }
            });
        }

        var customFieldsContainer = document.getElementById('custom-fields-container');
        var addCustomFieldButton = document.getElementById('add-custom-field');

        addCustomFieldButton.addEventListener('click', function() {
            var newField = document.createElement('div');
            newField.className = 'form-group';
            newField.style.display = 'flex';
            newField.style.gap = '8px';
            newField.style.alignItems = 'center';
            newField.innerHTML = `
                <input type="text" class="form-control" style="flex:1;" name="custom_field_name[]" placeholder="Name">
                <input type="text" class="form-control" style="flex:1;" name="custom_field_value[]" placeholder="Value">
                <button type="button" class="remove-custom-field btn btn-danger btn-sm">-</button>
            `;
            customFieldsContainer.appendChild(newField);
        });

        customFieldsContainer.addEventListener('click', function(event) {
            if (event.target.classList.contains('remove-custom-field')) {
                var fieldContainer = event.target.parentNode;
                fieldContainer.parentNode.removeChild(fieldContainer);
            }
        });
    });
</script>

<script>
    document.addEventListener('DOMContentLoaded', function() {
        var coordInput = document.getElementById('coordinates');
        var initCoords = coordInput ? CuarteroMap.parseCoords(coordInput.value) : null;
        var cmap = CuarteroMap.create('map', {
            mode: 'picker',
            center: initCoords || undefined,
            showLocate: true,
            onPick: function(lat, lng) {
                if (coordInput) coordInput.value = lat + ',' + lng;
            }
        });
        if (coordInput && cmap) {
            coordInput.addEventListener('change', function() {
                var c = CuarteroMap.parseCoords(this.value);
                if (c) {
                    cmap.setPickerPin(c[0], c[1], false);
                    cmap.setCenter(c[0], c[1]);
                }
            });
        }
    });
</script>
{/literal}

<script>
    function deletePhoto(id) {
        if (confirm('Delete photo?')) {
            if (confirm('Are you sure to delete photo?')) {
                window.location.href = '{Text::url('')}customers/edit/' + id + '/deletePhoto';
            }
        }
        return false;
    }
</script>

{include file="sections/footer.tpl"}
