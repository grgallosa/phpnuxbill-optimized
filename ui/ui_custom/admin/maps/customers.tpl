{include file="sections/header.tpl"}

<div class="panel panel-hovered mb20 panel-primary">
    <div class="panel-heading" style="display:flex; align-items:center; justify-content:space-between; gap:10px;">
        <span>{Lang::T('Customer Geo Location Information')}</span>
        <span id="mapResultCount" class="pill" style="font-size:11.5px;"></span>
    </div>
    <div class="panel-body" style="padding: 0;">
        <form id="site-search" method="post" action="{Text::url('map/customer/')}">
            <input type="hidden" name="_route" value="map/customer">
            <div class="nux-toolbar">
                <div class="nux-field" style="flex: 1 1 260px; min-width: 200px;">
                    <label for="mapSearch">{Lang::T('Search')}</label>
                    <div class="nux-search">
                        <i class="ph-bold ph-magnifying-glass search-icon"></i>
                        <input type="text" id="mapSearch" name="search" class="form-control" value="{$search|escape:'html'}"
                            placeholder="{Lang::T('Search customer, username, address, or Cuartero place...')}" autocomplete="off">
                    </div>
                </div>
            </div>
        </form>
        <div id="mapPlaceMatches" class="nux-map-places" hidden></div>
        <div id="map" style="width: 100%; height: 70vh; border: 0; border-radius: 0 0 var(--radius-lg) var(--radius-lg);"></div>
    </div>
</div>

{include file="pagination.tpl"}

{literal}
<script>
document.addEventListener('DOMContentLoaded', function() {
    function escHtml(v) {
        return String(v === null || v === undefined ? '' : v)
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
    }
    var customers = {/literal}{$customers|json_encode}{literal} || [];
    var allMarkers = [];
    customers.forEach(function(customer) {
        var c = CuarteroMap.parseCoords(customer.coordinates);
        if (!c) return;
        var popupContent = "<strong>Name</strong>: " + escHtml(customer.name) + "<br>" +
            "<strong>Info</strong>: " + escHtml(customer.info) + "<br>" +
            "<strong>Balance</strong>: " + escHtml(customer.balance || 0) + "<br>" +
            "<strong>Address</strong>: " + escHtml(customer.address) + "<br>" +
            "<a href='{/literal}{Text::url('customers/view/')}{literal}" + encodeURIComponent(customer.id) + "'>More Info</a> &bull; " +
            "<a href='https://www.google.com/maps/dir//" + encodeURIComponent(customer.direction || '') + "' target='maps'>Get Direction</a>";
        allMarkers.push({
            coords: c,
            label: customer.name || customer.username || '',
            color: 'var(--blue)',
            popupHtml: popupContent,
            searchText: [customer.name, customer.username, customer.info, customer.address, customer.direction].join(' ').toLowerCase()
        });
    });

    var cmap = CuarteroMap.create('map', {
        mode: 'view',
        fitBounds: allMarkers.length > 0,
        showLocate: true,
        markers: allMarkers
    });

    var searchInput = document.getElementById('mapSearch');
    var placeBar = document.getElementById('mapPlaceMatches');
    var countEl = document.getElementById('mapResultCount');

    function updateCount(n) {
        if (countEl) countEl.textContent = n + ' ' + (n === 1 ? 'customer' : 'customers');
    }
    updateCount(allMarkers.length);

    function applyFilter() {
        var q = (searchInput.value || '').trim().toLowerCase();
        var filtered = q ? allMarkers.filter(function(m) { return m.searchText.indexOf(q) !== -1; }) : allMarkers;
        cmap.setMarkers(filtered);
        updateCount(filtered.length);

        var places = q ? cmap.findPlaces(q).slice(0, 8) : [];
        placeBar.innerHTML = '';
        if (places.length) {
            var lbl = document.createElement('span');
            lbl.style.fontSize = '11.5px';
            lbl.style.color = 'var(--text-3)';
            lbl.textContent = 'Places:';
            placeBar.appendChild(lbl);
            places.forEach(function(pl) {
                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'nux-map-place-chip';
                btn.innerHTML = '<i class="ph-bold ph-map-pin"></i> ' + pl.name + ' <span style="opacity:.6">(' + pl.kind + ')</span>';
                btn.addEventListener('click', function() { cmap.focusPlace(pl); });
                placeBar.appendChild(btn);
            });
            placeBar.hidden = false;
        } else {
            placeBar.hidden = true;
        }
    }

    if (searchInput) {
        searchInput.addEventListener('input', applyFilter);
        if (searchInput.value.trim()) applyFilter();
    }
});
</script>
{/literal}
{include file="sections/footer.tpl"}
