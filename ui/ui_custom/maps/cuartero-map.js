(function (window) {
    'use strict';

    var SVG_NS = 'http://www.w3.org/2000/svg';

    function svgEl(tag, attrs) {
        var el = document.createElementNS(SVG_NS, tag);
        if (attrs) {
            for (var k in attrs) {
                if (Object.prototype.hasOwnProperty.call(attrs, k)) {
                    el.setAttribute(k, String(attrs[k]));
                }
            }
        }
        return el;
    }

    function domEl(tag, cls, text) {
        var el = document.createElement(tag);
        if (cls) el.className = cls;
        if (text !== undefined && text !== null) el.textContent = String(text);
        return el;
    }

    function parseCoords(val) {
        if (Array.isArray(val) && val.length >= 2) {
            var a = parseFloat(val[0]), b = parseFloat(val[1]);
            return (!isNaN(a) && !isNaN(b)) ? [a, b] : null;
        }
        if (typeof val === 'string') {
            var parts = val.replace(/[\[\]]/g, '').split(',');
            if (parts.length >= 2) {
                var lat = parseFloat(parts[0].trim()), lng = parseFloat(parts[1].trim());
                return (!isNaN(lat) && !isNaN(lng)) ? [lat, lng] : null;
            }
        }
        return null;
    }

    function create(target, opts) {
        var container = typeof target === 'string' ? document.getElementById(target) : target;
        if (!container) return null;

        opts = opts || {};
        var geo = window.CUARTERO_GEO || {
            bbox: { south: 11.2723, north: 11.3548, west: 122.6584, east: 122.8551 },
            center: [11.3116, 122.7526],
            barangays: [],
            roads: { major: [], minor: [] },
            rivers: [],
            places: []
        };

        var bbox = geo.bbox;
        var lat0 = (bbox.south + bbox.north) / 2;
        var cosLat = Math.cos(lat0 * Math.PI / 180);
        // Project lat/lng into a 1000-unit wide local coordinate space
        var BASE_W = 1000;
        var lonSpan = Math.max(0.01, (bbox.east - bbox.west) * cosLat);
        var latSpan = Math.max(0.01, bbox.north - bbox.south);
        var BASE_H = BASE_W * (latSpan / lonSpan);
        var PX_PER_METER = BASE_W / (lonSpan * 111320);

        function project(lat, lng) {
            var x = ((lng - bbox.west) * cosLat / lonSpan) * BASE_W;
            var y = ((bbox.north - lat) / latSpan) * BASE_H;
            return [x, y];
        }

        function unproject(x, y) {
            var lng = bbox.west + (x / BASE_W) * (lonSpan / cosLat);
            var lat = bbox.north - (y / BASE_H) * latSpan;
            return [lat, lng];
        }

        function pathD(pts, close) {
            if (!pts || !pts.length) return '';
            var d = '';
            for (var i = 0; i < pts.length; i++) {
                var p = project(pts[i][0], pts[i][1]);
                d += (i === 0 ? 'M' : 'L') + p[0].toFixed(2) + ' ' + p[1].toFixed(2);
            }
            return close ? d + 'Z' : d;
        }

        // Clear & prepare container
        container.innerHTML = '';
        container.classList.add('nux-cmap');

        var svg = svgEl('svg', {
            'class': 'nux-cmap-svg',
            'preserveAspectRatio': 'xMidYMid meet'
        });

        var gBase = svgEl('g', { 'class': 'nux-cmap-base' });
        var gRivers = svgEl('g', { 'class': 'nux-cmap-rivers' });
        var gBuildings = svgEl('g', { 'class': 'nux-cmap-buildings' });
        var gRoadsMinor = svgEl('g', { 'class': 'nux-cmap-roads-minor' });
        var gRoadsMajor = svgEl('g', { 'class': 'nux-cmap-roads-major' });
        var gLabels = svgEl('g', { 'class': 'nux-cmap-labels' });
        var gPois = svgEl('g', { 'class': 'nux-cmap-pois' });
        var gCoverage = svgEl('g', { 'class': 'nux-cmap-coverage' });
        var gMarkers = svgEl('g', { 'class': 'nux-cmap-markers' });

        // Barangay polygons
        (geo.barangays || []).forEach(function (b) {
            gBase.appendChild(svgEl('path', {
                'd': pathD(b.p, true),
                'class': 'nux-cmap-brgy'
            }));
        });

        // Rivers
        (geo.rivers || []).forEach(function (r) {
            gRivers.appendChild(svgEl('path', { 'd': pathD(r, false) }));
        });

        // Buildings / houses (combined into a single <path> for 60fps performance)
        if (geo.buildings && geo.buildings.length) {
            var bd = '';
            var sz = 0.7;
            var half = sz / 2;
            for (var bi = 0; bi < geo.buildings.length; bi++) {
                var bp = project(geo.buildings[bi][0], geo.buildings[bi][1]);
                bd += 'M' + (bp[0] - half).toFixed(2) + ' ' + (bp[1] - half).toFixed(2) + 'h' + sz + 'v' + sz + 'h-' + sz + 'z';
            }
            gBuildings.appendChild(svgEl('path', { 'd': bd }));
        }

        // Roads
        ((geo.roads && geo.roads.minor) || []).forEach(function (r) {
            gRoadsMinor.appendChild(svgEl('path', { 'd': pathD(r, false) }));
        });
        ((geo.roads && geo.roads.major) || []).forEach(function (r) {
            gRoadsMajor.appendChild(svgEl('path', { 'd': pathD(r, false) }));
        });

        // Place labels (Cuartero Poblacion + service barangays)
        (geo.places || []).forEach(function (pl) {
            var p = project(pl.c[0], pl.c[1]);
            var isTown = pl.t === 'town';
            var gPlace = svgEl('g', {
                'class': isTown ? 'nux-cmap-place-group is-town' : 'nux-cmap-place-group',
                'data-x': p[0].toFixed(2),
                'data-y': p[1].toFixed(2)
            });
            gPlace.appendChild(svgEl('circle', {
                'cx': '0',
                'cy': '0',
                'r': isTown ? '4' : '3',
                'class': isTown ? 'nux-cmap-place-dot is-town' : 'nux-cmap-place-dot'
            }));
            var txt = svgEl('text', {
                'x': '0',
                'y': isTown ? '-8' : '-7',
                'class': isTown ? 'nux-cmap-place is-town' : 'nux-cmap-place'
            });
            txt.textContent = pl.n;
            gPlace.appendChild(txt);
            gLabels.appendChild(gPlace);
        });

        // POIs (schools, halls, shops, landmarks — shown when zoomed in)
        (geo.pois || []).forEach(function (poi) {
            var p = project(poi.c[0], poi.c[1]);
            var gPoi = svgEl('g', {
                'class': 'nux-cmap-poi-group is-' + (poi.k || 'poi'),
                'data-x': p[0].toFixed(2),
                'data-y': p[1].toFixed(2)
            });
            gPoi.appendChild(svgEl('circle', {
                'cx': '0',
                'cy': '0',
                'r': '2.5',
                'class': 'nux-cmap-poi-dot'
            }));
            var txt = svgEl('text', {
                'x': '5',
                'y': '3',
                'class': 'nux-cmap-poi-label'
            });
            txt.textContent = poi.n;
            gPoi.appendChild(txt);
            gPois.appendChild(gPoi);
        });

        svg.appendChild(gBase);
        svg.appendChild(gRivers);
        svg.appendChild(gBuildings);
        svg.appendChild(gRoadsMinor);
        svg.appendChild(gRoadsMajor);
        svg.appendChild(gPois);
        svg.appendChild(gLabels);
        svg.appendChild(gCoverage);
        svg.appendChild(gMarkers);
        container.appendChild(svg);

        // Controls
        var controls = domEl('div', 'nux-cmap-controls');
        var btnIn = domEl('button', 'nux-cmap-btn');
        btnIn.type = 'button';
        btnIn.title = 'Zoom in';
        btnIn.setAttribute('aria-label', 'Zoom in');
        btnIn.innerHTML = '<i class="ph-bold ph-plus"></i>';

        var btnOut = domEl('button', 'nux-cmap-btn');
        btnOut.type = 'button';
        btnOut.title = 'Zoom out';
        btnOut.setAttribute('aria-label', 'Zoom out');
        btnOut.innerHTML = '<i class="ph-bold ph-minus"></i>';

        var btnReset = domEl('button', 'nux-cmap-btn');
        btnReset.type = 'button';
        btnReset.title = 'Center on Cuartero';
        btnReset.setAttribute('aria-label', 'Center on Cuartero');
        btnReset.innerHTML = '<i class="ph-bold ph-crosshair"></i>';

        controls.appendChild(btnIn);
        controls.appendChild(btnOut);
        controls.appendChild(btnReset);

        if (opts.showLocate && navigator.geolocation) {
            var btnLoc = domEl('button', 'nux-cmap-btn');
            btnLoc.type = 'button';
            btnLoc.title = 'Use my location';
            btnLoc.setAttribute('aria-label', 'Use my location');
            btnLoc.innerHTML = '<i class="ph-bold ph-navigation-arrow"></i>';
            btnLoc.addEventListener('click', function () {
                navigator.geolocation.getCurrentPosition(function (pos) {
                    setCenter(pos.coords.latitude, pos.coords.longitude, vb.w * 0.4);
                    if (opts.mode === 'picker') {
                        setPickerPin(pos.coords.latitude, pos.coords.longitude, true);
                    }
                });
            });
            controls.appendChild(btnLoc);
        }
        container.appendChild(controls);

        // Offline badge
        var badge = domEl('div', 'nux-cmap-badge', 'Cuartero, Capiz \u00b7 Offline');
        container.appendChild(badge);

        // Popover
        var popover = domEl('div', 'nux-cmap-popover');
        popover.hidden = true;
        var popClose = domEl('button', 'nux-cmap-pop-close');
        popClose.type = 'button';
        popClose.setAttribute('aria-label', 'Close');
        popClose.innerHTML = '&times;';
        var popBody = domEl('div', 'nux-cmap-pop-body');
        popover.appendChild(popClose);
        popover.appendChild(popBody);
        container.appendChild(popover);

        popClose.addEventListener('click', function () {
            popover.hidden = true;
        });

        // ViewBox state
        var rect0 = container.getBoundingClientRect();
        var aspect = (rect0.width > 0 && rect0.height > 0) ? (rect0.width / rect0.height) : (16 / 9);
        var defaultW = BASE_W * 1.05;
        var vb = { x: 0, y: 0, w: defaultW, h: defaultW / aspect };

        function syncAspect() {
            var r = container.getBoundingClientRect();
            if (r.width > 0 && r.height > 0) {
                var cx = vb.x + vb.w / 2;
                var cy = vb.y + vb.h / 2;
                aspect = r.width / r.height;
                vb.h = vb.w / aspect;
                vb.x = cx - vb.w / 2;
                vb.y = cy - vb.h / 2;
            }
        }

        function applyViewBox() {
            svg.setAttribute('viewBox', vb.x.toFixed(2) + ' ' + vb.y.toFixed(2) + ' ' + vb.w.toFixed(2) + ' ' + vb.h.toFixed(2));
            // Scale stroke/markers slightly with zoom so labels stay readable
            var scale = vb.w / BASE_W;
            container.style.setProperty('--map-scale', scale.toFixed(4));
            var markerEls = gMarkers.querySelectorAll('.nux-cmap-pin');
            for (var i = 0; i < markerEls.length; i++) {
                var mx = markerEls[i].getAttribute('data-x');
                var my = markerEls[i].getAttribute('data-y');
                markerEls[i].setAttribute('transform', 'translate(' + mx + ',' + my + ') scale(' + (scale * 1.15).toFixed(4) + ')');
            }
            var labelGroups = gLabels.querySelectorAll('.nux-cmap-place-group');
            for (var j = 0; j < labelGroups.length; j++) {
                var lx = labelGroups[j].getAttribute('data-x');
                var ly = labelGroups[j].getAttribute('data-y');
                labelGroups[j].setAttribute('transform', 'translate(' + lx + ',' + ly + ') scale(' + scale.toFixed(4) + ')');
            }
            var showPois = scale < 0.72;
            gPois.style.display = showPois ? '' : 'none';
            gBuildings.style.display = scale < 0.65 ? '' : 'none';
            if (showPois) {
                var poiGroups = gPois.querySelectorAll('.nux-cmap-poi-group');
                for (var k = 0; k < poiGroups.length; k++) {
                    var px = poiGroups[k].getAttribute('data-x');
                    var py = poiGroups[k].getAttribute('data-y');
                    poiGroups[k].setAttribute('transform', 'translate(' + px + ',' + py + ') scale(' + scale.toFixed(4) + ')');
                }
            }
        }

        function setCenter(lat, lng, targetW) {
            syncAspect();
            if (targetW) {
                vb.w = Math.max(40, Math.min(BASE_W * 1.6, targetW));
                vb.h = vb.w / aspect;
            }
            var p = project(lat, lng);
            vb.x = p[0] - vb.w / 2;
            vb.y = p[1] - vb.h / 2;
            applyViewBox();
        }

        function zoomAt(factor, clientX, clientY) {
            syncAspect();
            var r = container.getBoundingClientRect();
            var fx = (clientX !== undefined && r.width > 0) ? (clientX - r.left) / r.width : 0.5;
            var fy = (clientY !== undefined && r.height > 0) ? (clientY - r.top) / r.height : 0.5;
            var newW = Math.max(35, Math.min(BASE_W * 1.8, vb.w * factor));
            var newH = newW / aspect;
            vb.x += (vb.w - newW) * fx;
            vb.y += (vb.h - newH) * fy;
            vb.w = newW;
            vb.h = newH;
            applyViewBox();
        }

        btnIn.addEventListener('click', function () { zoomAt(0.72); });
        btnOut.addEventListener('click', function () { zoomAt(1.38); });
        btnReset.addEventListener('click', function () {
            var c = parseCoords(opts.center) || geo.center;
            setCenter(c[0], c[1], defaultW);
        });

        // Mouse drag pan & click-to-pick
        var dragging = false;
        var moved = false;
        var startPt = null;
        var startVb = null;

        svg.addEventListener('mousedown', function (e) {
            if (e.button !== 0) return;
            dragging = true;
            moved = false;
            startPt = { x: e.clientX, y: e.clientY };
            startVb = { x: vb.x, y: vb.y };
        });

        window.addEventListener('mousemove', function (e) {
            if (!dragging) return;
            var dx = e.clientX - startPt.x;
            var dy = e.clientY - startPt.y;
            if (Math.abs(dx) > 3 || Math.abs(dy) > 3) moved = true;
            var r = container.getBoundingClientRect();
            if (r.width <= 0 || r.height <= 0) return;
            vb.x = startVb.x - (dx / r.width) * vb.w;
            vb.y = startVb.y - (dy / r.height) * vb.h;
            applyViewBox();
        });

        window.addEventListener('mouseup', function (e) {
            if (!dragging) return;
            dragging = false;
            if (!moved && opts.mode === 'picker') {
                var r = container.getBoundingClientRect();
                if (r.width > 0 && r.height > 0 && e.target.closest && e.target.closest('.nux-cmap-svg')) {
                    var mx = vb.x + ((e.clientX - r.left) / r.width) * vb.w;
                    var my = vb.y + ((e.clientY - r.top) / r.height) * vb.h;
                    var coords = unproject(mx, my);
                    setPickerPin(coords[0], coords[1], true);
                }
            }
        });

        // Touch drag pan
        svg.addEventListener('touchstart', function (e) {
            if (e.touches.length === 1) {
                dragging = true;
                moved = false;
                startPt = { x: e.touches[0].clientX, y: e.touches[0].clientY };
                startVb = { x: vb.x, y: vb.y };
            }
        }, { passive: true });

        svg.addEventListener('touchmove', function (e) {
            if (!dragging || e.touches.length !== 1) return;
            var dx = e.touches[0].clientX - startPt.x;
            var dy = e.touches[0].clientY - startPt.y;
            if (Math.abs(dx) > 3 || Math.abs(dy) > 3) moved = true;
            var r = container.getBoundingClientRect();
            if (r.width <= 0 || r.height <= 0) return;
            vb.x = startVb.x - (dx / r.width) * vb.w;
            vb.y = startVb.y - (dy / r.height) * vb.h;
            applyViewBox();
        }, { passive: true });

        svg.addEventListener('touchend', function () {
            dragging = false;
        });

        svg.addEventListener('wheel', function (e) {
            e.preventDefault();
            zoomAt(e.deltaY > 0 ? 1.18 : 0.85, e.clientX, e.clientY);
        }, { passive: false });

        function addPinElement(lat, lng, color, titleText, popupHtml) {
            var p = project(lat, lng);
            var g = svgEl('g', {
                'class': 'nux-cmap-pin',
                'data-x': p[0].toFixed(2),
                'data-y': p[1].toFixed(2)
            });
            var circle = svgEl('circle', {
                'cx': '0',
                'cy': '0',
                'r': '7',
                'fill': color || 'var(--blue)',
                'stroke': 'var(--surface)',
                'stroke-width': '2'
            });
            g.appendChild(circle);

            if (titleText) {
                var tip = svgEl('text', {
                    'x': '10',
                    'y': '4',
                    'class': 'nux-cmap-pin-label'
                });
                tip.textContent = titleText;
                g.appendChild(tip);
            }

            if (popupHtml) {
                g.style.cursor = 'pointer';
                g.addEventListener('click', function (ev) {
                    ev.stopPropagation();
                    popBody.innerHTML = popupHtml;
                    popover.hidden = false;
                });
            }
            gMarkers.appendChild(g);
            return g;
        }

        function setMarkers(list) {
            gCoverage.innerHTML = '';
            gMarkers.innerHTML = '';
            var pts = [];
            (list || []).forEach(function (m) {
                var c = parseCoords(m.coords || [m.lat, m.lng]);
                if (!c) return;
                pts.push(project(c[0], c[1]));
                if (m.radiusMeters && m.radiusMeters > 0) {
                    var cp = project(c[0], c[1]);
                    gCoverage.appendChild(svgEl('circle', {
                        'cx': cp[0].toFixed(2),
                        'cy': cp[1].toFixed(2),
                        'r': (m.radiusMeters * PX_PER_METER).toFixed(2),
                        'fill': m.coverageFill || 'rgba(59, 130, 246, 0.12)',
                        'stroke': m.color || 'var(--blue)',
                        'stroke-width': '1',
                        'stroke-dasharray': '3 2'
                    }));
                }
                addPinElement(c[0], c[1], m.color, m.label, m.popupHtml);
            });

            if (opts.fitBounds && pts.length > 0) {
                syncAspect();
                if (pts.length === 1) {
                    var c0 = parseCoords(list[0].coords || [list[0].lat, list[0].lng]);
                    setCenter(c0[0], c0[1], BASE_W * 0.25);
                } else {
                    var minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity;
                    pts.forEach(function (p) {
                        if (p[0] < minX) minX = p[0];
                        if (p[0] > maxX) maxX = p[0];
                        if (p[1] < minY) minY = p[1];
                        if (p[1] > maxY) maxY = p[1];
                    });
                    var padX = Math.max(40, (maxX - minX) * 0.25);
                    var padY = Math.max(40, (maxY - minY) * 0.25);
                    var spanW = Math.max(80, (maxX - minX) + padX * 2);
                    var spanH = Math.max(80, (maxY - minY) + padY * 2);
                    if (spanW / spanH < aspect) spanW = spanH * aspect;
                    else spanH = spanW / aspect;
                    vb.w = Math.min(BASE_W * 1.8, spanW);
                    vb.h = vb.w / aspect;
                    vb.x = (minX + maxX) / 2 - vb.w / 2;
                    vb.y = (minY + maxY) / 2 - vb.h / 2;
                    applyViewBox();
                }
            } else {
                applyViewBox();
            }
        }

        function setPickerPin(lat, lng, notify) {
            gMarkers.innerHTML = '';
            addPinElement(lat, lng, 'var(--blue)', '', null);
            applyViewBox();
            if (notify && typeof opts.onPick === 'function') {
                opts.onPick(Number(lat.toFixed(6)), Number(lng.toFixed(6)));
            }
        }

        // Initial view
        var initCenter = parseCoords(opts.center) || geo.center;
        setCenter(initCenter[0], initCenter[1], opts.zoomWidth || (opts.mode === 'picker' ? BASE_W * 0.35 : defaultW));
        if (opts.mode === 'picker' && parseCoords(opts.center)) {
            setPickerPin(initCenter[0], initCenter[1], false);
        }
        if (opts.markers && opts.markers.length) {
            setMarkers(opts.markers);
        }

        window.addEventListener('resize', function () {
            syncAspect();
            applyViewBox();
        });

        function findPlaces(query) {
            var q = (query || '').trim().toLowerCase();
            if (!q) return [];
            var out = [];
            (geo.places || []).forEach(function (pl) {
                if (pl.n && pl.n.toLowerCase().indexOf(q) !== -1) {
                    out.push({ name: pl.n, kind: 'Barangay', coords: pl.c, zoomRatio: 0.28 });
                }
            });
            (geo.pois || []).forEach(function (poi) {
                if (poi.n && poi.n.toLowerCase().indexOf(q) !== -1) {
                    out.push({ name: poi.n, kind: poi.k || 'Landmark', coords: poi.c, zoomRatio: 0.18 });
                }
            });
            return out;
        }

        function focusPlace(place) {
            if (!place || !place.coords) return;
            setCenter(place.coords[0], place.coords[1], BASE_W * (place.zoomRatio || 0.25));
        }

        return {
            setMarkers: setMarkers,
            setCenter: setCenter,
            setPickerPin: setPickerPin,
            parseCoords: parseCoords,
            findPlaces: findPlaces,
            focusPlace: focusPlace
        };
    }

    window.CuarteroMap = {
        create: create,
        parseCoords: parseCoords
    };
})(window);
