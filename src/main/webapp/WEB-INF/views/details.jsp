<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>EarthyWay | Route Details</title>
                <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
                <link rel="stylesheet"
                    href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
                <!-- Free Maplibre CSS and JS CDN -->
                <link rel="stylesheet" href="https://unpkg.com/maplibre-gl@4.7.1/dist/maplibre-gl.css" />
                <script src="https://unpkg.com/maplibre-gl@4.7.1/dist/maplibre-gl.js"></script>
                <style>
                    .map-search-container input:focus {
                        outline: none;
                        border-color: #13ec37 !important;
                        box-shadow: 0 4px 12px rgba(19, 236, 55, 0.2) !important;
                    }

                    .autocomplete-suggestion:hover {
                        background-color: #f1f5f9;
                    }

                    .avatar-initials-circle {
                        width: 56px;
                        height: 56px;
                        border-radius: 12px;
                        background-color: var(--color-accent);
                        color: var(--color-primary-dark);
                        font-weight: 800;
                        font-size: 1.25rem;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                    }
                </style>
            </head>

            <body style="overflow: hidden;">

                <div class="app-shell">

                    <!-- Sidebar Navigation -->
                    <aside class="sidebar">
                        <div class="logo-container">
                            <div class="logo-icon">
                                <span class="material-symbols-outlined">eco</span>
                            </div>
                            <span class="logo-text">EarthyWay</span>
                        </div>

                        <nav class="nav-menu">
                            <a href="${pageContext.request.contextPath}/dashboard" class="nav-item">
                                <span class="material-symbols-outlined">dashboard</span>
                                <span>Dashboard</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/notifications" class="nav-item">
                                <span class="material-symbols-outlined">notifications</span>
                                <span>Notifications</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/profile" class="nav-item">
                                <span class="material-symbols-outlined">person</span>
                                <span>Profile / EcoScore</span>
                            </a>
                            <c:if test="${sessionScope.currentUser.admin}">
                                <a href="${pageContext.request.contextPath}/admin" class="nav-item">
                                    <span class="material-symbols-outlined">admin_panel_settings</span>
                                    <span>Admin Panel</span>
                                </a>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/logout" class="nav-item"
                                style="margin-top: auto; color: #ef4444;">
                                <span class="material-symbols-outlined">logout</span>
                                <span>Log Out</span>
                            </a>
                        </nav>
                    </aside>

                    <!-- Main Panel -->
                    <main class="main-panel" style="display: flex; flex-direction: column;">

                        <header class="app-header">
                            <h1 class="header-welcome">Route Details</h1>
                            <div class="header-actions">
                                <a href="${pageContext.request.contextPath}/dashboard" class="btn-secondary">
                                    <span class="material-symbols-outlined"
                                        style="vertical-align: middle;">arrow_back</span> Back
                                </a>
                            </div>
                        </header>

                        <div class="split-container" style="flex-grow: 1;">

                            <!-- Map Pane (Left) - Replacing with real MapLibre GL JS vector tiles -->
                            <div class="map-pane" style="position: relative; width: 100%; height: 100%;">
                                <div id="map"
                                    style="position: absolute; top: 0; bottom: 0; left: 0; right: 0; width: 100%; height: 100%;">
                                </div>

                                <!-- Autocomplete Search Widget -->
                                <div class="map-search-container"
                                    style="position: absolute; top: 16px; left: 16px; right: 16px; z-index: 11; display: flex; gap: 8px;">
                                    <input type="text" id="mapSearchInput" class="form-control"
                                        placeholder="Search along route..."
                                        style="flex-grow: 1; border-radius: 12px; box-shadow: 0 4px 10px rgba(0,0,0,0.15); background: white; color: black; border: 1px solid var(--color-border); padding: 12px 16px; font-weight: 600;">
                                    <div id="autocompleteResults"
                                        style="position: absolute; top: 52px; left: 0; right: 0; background: white; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.15); max-height: 200px; overflow-y: auto; display: none; z-index: 20; border: 1px solid var(--color-border);">
                                    </div>
                                </div>

                                <!-- Custom Pan/Zoom and Geolocation Controls -->
                                <div class="map-custom-controls"
                                    style="position: absolute; bottom: 24px; right: 16px; z-index: 10; display: flex; flex-direction: column; gap: 8px;">
                                    <button type="button" id="btnZoomIn" class="btn-map-control"
                                        style="width: 40px; height: 40px; border-radius: 12px; background: white; border: none; box-shadow: 0 4px 10px rgba(0,0,0,0.15); font-weight: bold; cursor: pointer; display: flex; align-items: center; justify-content: center; color: var(--color-primary-dark);"><span
                                            class="material-symbols-outlined">add</span></button>
                                    <button type="button" id="btnZoomOut" class="btn-map-control"
                                        style="width: 40px; height: 40px; border-radius: 12px; background: white; border: none; box-shadow: 0 4px 10px rgba(0,0,0,0.15); font-weight: bold; cursor: pointer; display: flex; align-items: center; justify-content: center; color: var(--color-primary-dark);"><span
                                            class="material-symbols-outlined">remove</span></button>
                                    <button type="button" id="btnLocate" class="btn-map-control"
                                        style="width: 40px; height: 40px; border-radius: 12px; background: white; border: none; box-shadow: 0 4px 10px rgba(0,0,0,0.15); font-weight: bold; cursor: pointer; display: flex; align-items: center; justify-content: center; color: var(--color-primary-dark);"><span
                                            class="material-symbols-outlined">my_location</span></button>
                                </div>

                                <div class="map-control"
                                    style="position: absolute; top: 80px; left: 16px; z-index: 10; font-size: 0.8rem; background: rgba(255,255,255,0.9); padding: 8px 12px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); color: var(--color-primary-dark); font-weight: bold;">
                                    Route: ${ride.source} &rarr; ${ride.destination}
                                </div>
                            </div>

                            <!-- Detail Pane (Right) -->
                            <div class="detail-pane">

                                <!-- Alerts for Booking -->
                                <c:if test="${not empty param.error}">
                                    <div class="alert-box alert-error">
                                        ${param.error}
                                    </div>
                                </c:if>

                                <!-- Driver Profile section -->
                                <div>
                                    <h3 class="co2-label" style="margin-bottom: 8px;">DRIVER PROFILE</h3>
                                    <div class="driver-detail-box">
                                        <c:choose>
                                            <c:when test="${not empty driver.avatarPath}">
                                                <img src="${driver.avatarPath}" alt="${ride.driverName}"
                                                    style="width: 56px; height: 56px; border-radius: 12px; object-fit: cover;">
                                            </c:when>
                                            <c:otherwise>
                                                <div class="avatar-initials-circle">${driver.initials}</div>
                                            </c:otherwise>
                                        </c:choose>
                                        <div>
                                            <p
                                                style="font-weight: 800; font-size: 1.1rem; color: var(--color-text-main);">
                                                ${ride.driverName}</p>
                                            <div class="driver-rating">
                                                <span class="material-symbols-outlined"
                                                    style="font-size: 14px; fill: 1; color: var(--color-yellow);">star</span>
                                                <strong>${driverStats.rating}</strong>
                                                <c:choose>
                                                    <c:when test="${driverStats.rating == 'New'}">
                                                        <span class="tag-badge"
                                                            style="background-color: var(--color-accent); color: var(--color-primary-dark); font-size: 0.6rem; padding: 2px 6px; border-radius: 6px;">NEW</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span
                                                            style="color: var(--color-text-muted); font-size: 0.75rem;">(Real
                                                            dynamic score)</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                            <span class="tag-badge"
                                                style="background-color: var(--color-accent); color: var(--color-primary-dark); font-size: 0.65rem; margin-top: 4px; display: inline-block;">VERIFIED
                                                DRIVER</span>
                                        </div>
                                    </div>
                                </div>

                                <!-- Schedule -->
                                <div>
                                    <h3 class="co2-label" style="margin-bottom: 12px;">SCHEDULE</h3>
                                    <div class="route-timeline">
                                        <div class="timeline-node">
                                            <p class="node-title">${ride.source}</p>
                                            <p class="node-desc">Departure station</p>
                                        </div>
                                        <div class="timeline-node destination">
                                            <p class="node-title">${ride.destination}</p>
                                            <p class="node-desc">${ride.rideDate}</p>
                                        </div>
                                    </div>
                                </div>

                                <!-- Car & Price Details -->
                                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                                    <div class="driver-detail-box"
                                        style="flex-direction: column; align-items: flex-start; gap: 4px; padding: 16px;">
                                        <span class="co2-label" style="font-size: 0.6rem;">VEHICLE</span>
                                        <div
                                            style="display: flex; align-items: center; gap: 6px; font-weight: 800; font-size: 0.85rem;">
                                            <span class="material-symbols-outlined"
                                                style="color: var(--color-primary-dark);">electric_car</span>
                                            <span>${not empty vehicle ? vehicle.make : 'Tesla'} ${not empty vehicle ?
                                                vehicle.model : 'Model 3'}</span>
                                        </div>
                                        <span
                                            style="font-size: 0.65rem; color: var(--color-text-muted); text-transform: uppercase;">
                                            ${not empty vehicle ? vehicle.color : 'WHITE'} • ${not empty vehicle ?
                                            vehicle.fuelType : 'EV'}
                                        </span>
                                    </div>
                                    <div class="driver-detail-box"
                                        style="flex-direction: column; align-items: flex-start; gap: 4px; padding: 16px;">
                                        <span class="co2-label" style="font-size: 0.6rem;">PRICE PER SEAT</span>
                                        <div
                                            style="display: flex; align-items: center; gap: 6px; font-weight: 800; font-size: 1.25rem; color: var(--color-primary-dark);">
                                            <span class="material-symbols-outlined">payments</span>
                                            <span>
                                                <fmt:formatNumber value="${ride.fare}" type="currency"
                                                    currencySymbol="₹" />
                                            </span>
                                        </div>
                                    </div>
                                </div>

                                <!-- Ride Rules -->
                                <div>
                                    <h3 class="co2-label" style="margin-bottom: 8px;">RIDE RULES</h3>
                                    <div style="display: flex; gap: 8px; flex-wrap: wrap;">
                                        <c:choose>
                                            <c:when test="${not empty ride.rideRules}">
                                                <c:if test="${ride.hasRule('No Smoking')}">
                                                    <span class="tag-badge seats"
                                                        style="display: flex; align-items: center; gap: 4px;">
                                                        <span class="material-symbols-outlined"
                                                            style="font-size: 14px;">smoke_free</span> No Smoking
                                                    </span>
                                                </c:if>
                                                <c:if test="${ride.hasRule('Pets Welcome')}">
                                                    <span class="tag-badge seats"
                                                        style="display: flex; align-items: center; gap: 4px;">
                                                        <span class="material-symbols-outlined"
                                                            style="font-size: 14px;">pets</span> Pets Welcome
                                                    </span>
                                                </c:if>
                                                <c:if test="${ride.hasRule('Large Trunk')}">
                                                    <span class="tag-badge seats"
                                                        style="display: flex; align-items: center; gap: 4px;">
                                                        <span class="material-symbols-outlined"
                                                            style="font-size: 14px;">luggage</span> Large Trunk
                                                    </span>
                                                </c:if>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="tag-badge seats">Standard Green Ride</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>

                                <!-- Action Button & Bookings Form -->
                                <div
                                    style="margin-top: auto; padding-top: 16px; border-top: 1px solid var(--color-border);">
                                    <c:choose>
                                        <c:when test="${ride.driverId == sessionScope.currentUser.userId}">
                                            <div class="alert-box alert-success"
                                                style="background-color: #f1f5f9; color: var(--color-text-muted); border-left-color: #94a3b8; text-align: center; font-size: 0.85rem;">
                                                This is your published ride. You cannot book your own ride.
                                            </div>
                                        </c:when>
                                        <c:when test="${ride.seatsAvailable <= 0}">
                                            <div class="alert-box alert-error" style="text-align: center;">
                                                All seats are fully booked!
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <form action="${pageContext.request.contextPath}/bookings" method="POST"
                                                id="bookingForm">
                                                <input type="hidden" name="rideId" value="${ride.rideId}">

                                                <div class="form-group" style="margin-bottom: 16px;">
                                                    <label class="form-label" for="seats_booked">Seats to Book</label>
                                                    <select name="seats_booked" id="seats_booked" class="form-control"
                                                        onchange="updateButtonText(this.value)">
                                                        <c:forEach var="i" begin="1" end="${ride.seatsAvailable}">
                                                            <option value="${i}">${i}</option>
                                                        </c:forEach>
                                                    </select>
                                                </div>

                                                <button type="submit" class="btn-primary form-submit-btn"
                                                    style="border-radius: 16px;">
                                                    <span id="bookingBtnText">Book 1 Seat</span>
                                                    <span class="material-symbols-outlined">arrow_forward</span>
                                                </button>
                                            </form>
                                        </c:otherwise>
                                    </c:choose>

                                    <p
                                        style="text-align: center; font-size: 0.65rem; color: var(--color-text-muted); font-weight: 700; text-transform: uppercase; margin-top: 12px; letter-spacing: 1px;">
                                        ${ride.seatsAvailable} seat(s) remaining
                                    </p>
                                </div>

                            </div>

                        </div>
                    </main>
                </div>

                <script>
                    function updateButtonText(val) {
                        document.getElementById('bookingBtnText').innerText = "Book " + val + " Seat" + (val > 1 ? "s" : "");
                    }

                    document.addEventListener("DOMContentLoaded", () => {
                        // Setup coordinates safe default
                        const srcLat = ${ ride.sourceLat != 0.0 ? ride.sourceLat : 'null'
                    };
                    const srcLng = ${ ride.sourceLng != 0.0 ? ride.sourceLng : 'null'};
                    const dstLat = ${ ride.destLat != 0.0 ? ride.destLat : 'null'};
                    const dstLng = ${ ride.destLng != 0.0 ? ride.destLng : 'null'};

                    let map;
                    let markers = [];

                    try {
                        // Initialize MapLibre GL JS map using OpenFreeMap vector tiles (LIBERTY)
                        map = new maplibregl.Map({
                            container: 'map',
                            style: 'https://tiles.openfreemap.org/styles/liberty', // Exactly Liberty as requested
                            center: [srcLng || 77.2090, srcLat || 28.6139], // Default Delhi coordinates
                            zoom: 7,
                            attributionControl: false
                        });

                        // Add Attribution
                        map.addControl(new maplibregl.AttributionControl({
                            customAttribution: '© OpenStreetMap contributors'
                        }));

                        // Ensure container size is updated after standard grid panel layout loads
                        setTimeout(() => {
                            if (map) map.resize();
                        }, 100);

                        // Add Green marker for departure
                        if (srcLat && srcLng) {
                            const departureMarker = new maplibregl.Marker({ color: '#13ec37' })
                                .setLngLat([srcLng, srcLat])
                                .setPopup(new maplibregl.Popup().setHTML('<strong>Departure: ${ride.source}</strong>'))
                                .addTo(map);
                            markers.push(departureMarker);
                        }

                        // Add Dark/Black marker for arrival
                        if (dstLat && dstLng) {
                            const arrivalMarker = new maplibregl.Marker({ color: '#111827' })
                                .setLngLat([dstLng, dstLat])
                                .setPopup(new maplibregl.Popup().setHTML('<strong>Arrival: ${ride.destination}</strong>'))
                                .addTo(map);
                            markers.push(arrivalMarker);
                        }

                        // Fit map bounds to show both markers nicely
                        if (srcLat && srcLng && dstLat && dstLng) {
                            const bounds = new maplibregl.LngLatBounds();
                            bounds.extend([srcLng, srcLat]);
                            bounds.extend([dstLng, dstLat]);
                            map.fitBounds(bounds, { padding: 80 });

                            // Draw route polyline function to avoid race conditions
                            const drawRoute = (geometry) => {
                                if (!map.getSource('route')) {
                                    map.addSource('route', {
                                        type: 'geojson',
                                        data: {
                                            type: 'Feature',
                                            properties: {},
                                            geometry: geometry
                                        }
                                    });
                                    map.addLayer({
                                        id: 'route',
                                        type: 'line',
                                        source: 'route',
                                        layout: {
                                            'line-join': 'round',
                                            'line-cap': 'round'
                                        },
                                        paint: {
                                            'line-color': '#13ec37',
                                            'line-width': 5,
                                            'line-opacity': 0.8
                                        }
                                    });
                                }
                            };

                            // Query OSRM for dynamic route polyline
                            fetch(`https://router.project-osrm.org/route/v1/driving/${srcLng},${srcLat};${dstLng},${dstLat}?overview=full&geometries=geojson`)
                                .then(res => res.json())
                                .then(data => {
                                    if (data.routes && data.routes.length > 0) {
                                        const geometry = data.routes[0].geometry;
                                        if (map.loaded()) {
                                            drawRoute(geometry);
                                        } else {
                                            map.on('load', () => drawRoute(geometry));
                                        }
                                    }
                                })
                                .catch(err => console.error("OSRM Routing API Error:", err));
                        }

                        // Clicking map triggers reverse geocoding via Nominatim
                        map.on('click', (e) => {
                            const coords = e.lngLat;
                            fetch(`https://nominatim.openstreetmap.org/reverse?format=json&lat=${coords.lat}&lon=${coords.lng}`)
                                .then(res => res.json())
                                .then(data => {
                                    const name = data.display_name || "Selected Location";
                                    new maplibregl.Popup()
                                        .setLngLat(coords)
                                        .setHTML(`<div style="padding:8px; color:black; font-family:sans-serif; font-size:0.8rem; line-height: 1.4;">
                                            <strong>\${name}</strong><br>
                                            <span style="color:#666; font-size:0.75rem;">Coords: \${coords.lat.toFixed(4)}, \${coords.lng.toFixed(4)}</span>
                                          </div>`)
                                        .addTo(map);
                                })
                                .catch(err => console.error(err));
                        });

                    } catch (error) {
                        console.error("MapLibre GL Map initialization failed safely:", error);
                    }

                    // Wire up Zoom Controls +/-
                    const btnZoomIn = document.getElementById('btnZoomIn');
                    if (btnZoomIn) {
                        btnZoomIn.addEventListener('click', () => {
                            if (map) map.zoomIn();
                        });
                    }

                    const btnZoomOut = document.getElementById('btnZoomOut');
                    if (btnZoomOut) {
                        btnZoomOut.addEventListener('click', () => {
                            if (map) map.zoomOut();
                        });
                    }

                    // Wire up Locate Me Control
                    const btnLocate = document.getElementById('btnLocate');
                    if (btnLocate) {
                        btnLocate.addEventListener('click', () => {
                            if (navigator.geolocation) {
                                navigator.geolocation.getCurrentPosition(position => {
                                    const lat = position.coords.latitude;
                                    const lon = position.coords.longitude;
                                    if (map) {
                                        map.flyTo({ center: [lon, lat], zoom: 12 });
                                        new maplibregl.Marker({ color: '#3b82f6' })
                                            .setLngLat([lon, lat])
                                            .setPopup(new maplibregl.Popup().setHTML('<strong>You are here</strong>'))
                                            .addTo(map);
                                    }
                                }, () => {
                                    alert("Geolocation failed or denied.");
                                });
                            } else {
                                alert("Geolocation is not supported by your browser.");
                            }
                        });
                    }

                    // Autocomplete handling with Photon API (with debounce of 300ms)
                    let debounceTimer;
                    const searchInput = document.getElementById('mapSearchInput');
                    const resultsBox = document.getElementById('autocompleteResults');
                    let searchMarker = null;
                    let activeSuggestionIndex = -1;
                    let currentSuggestions = [];

                    const highlightSuggestion = (index) => {
                        const items = resultsBox.querySelectorAll('.autocomplete-suggestion');
                        items.forEach((item, idx) => {
                            if (idx === index) {
                                item.style.backgroundColor = '#f1f5f9';
                            } else {
                                item.style.backgroundColor = 'transparent';
                            }
                        });
                    };

                    const selectSuggestion = (f) => {
                        if (!f) return;
                        const props = f.properties;
                        const geom = f.geometry;
                        const lng = geom.coordinates[0];
                        const lat = geom.coordinates[1];

                        const labelParts = [];
                        if (props.name) labelParts.push(props.name);
                        if (props.city) labelParts.push(props.city);
                        if (props.country) labelParts.push(props.country);
                        const nameLabel = labelParts.join(', ');

                        if (map) {
                            map.flyTo({ center: [lng, lat], zoom: 12 });

                            if (searchMarker) {
                                searchMarker.setLngLat([lng, lat]);
                                searchMarker.setPopup(new maplibregl.Popup().setHTML(`<strong>\${props.name || 'Searched Location'}</strong>`));
                            } else {
                                searchMarker = new maplibregl.Marker({ color: '#ea580c' })
                                    .setLngLat([lng, lat])
                                    .setPopup(new maplibregl.Popup().setHTML(`<strong>\${props.name || 'Searched Location'}</strong>`))
                                    .addTo(map);
                            }
                        }

                        searchInput.value = nameLabel;
                        resultsBox.style.display = 'none';
                        activeSuggestionIndex = -1;
                    };

                    if (searchInput && resultsBox) {
                        searchInput.addEventListener('keydown', (e) => {
                            const items = resultsBox.querySelectorAll('.autocomplete-suggestion');
                            if (resultsBox.style.display === 'block' && items.length > 0) {
                                if (e.key === 'ArrowDown') {
                                    e.preventDefault();
                                    activeSuggestionIndex = (activeSuggestionIndex + 1) % items.length;
                                    highlightSuggestion(activeSuggestionIndex);
                                } else if (e.key === 'ArrowUp') {
                                    e.preventDefault();
                                    activeSuggestionIndex = (activeSuggestionIndex - 1 + items.length) % items.length;
                                    highlightSuggestion(activeSuggestionIndex);
                                } else if (e.key === 'Enter') {
                                    e.preventDefault();
                                    if (activeSuggestionIndex >= 0 && activeSuggestionIndex < currentSuggestions.length) {
                                        selectSuggestion(currentSuggestions[activeSuggestionIndex]);
                                    }
                                } else if (e.key === 'Escape') {
                                    e.preventDefault();
                                    resultsBox.style.display = 'none';
                                    searchInput.blur();
                                }
                            }
                        });

                        searchInput.addEventListener('input', (e) => {
                            clearTimeout(debounceTimer);
                            const query = e.target.value.trim();
                            if (query.length < 3) {
                                resultsBox.style.display = 'none';
                                return;
                            }

                            debounceTimer = setTimeout(() => {
                                try {
                                    fetch(`https://photon.komoot.io/api/?q=\${encodeURIComponent(query)}&limit=5`)
                                        .then(res => {
                                            if (!res.ok) throw new Error("HTTP error " + res.status);
                                            return res.json();
                                        })
                                        .then(data => {
                                            resultsBox.innerHTML = '';
                                            activeSuggestionIndex = -1;
                                            currentSuggestions = data.features || [];
                                            if (currentSuggestions.length > 0) {
                                                currentSuggestions.forEach((f, idx) => {
                                                    const props = f.properties;
                                                    const labelParts = [];
                                                    if (props.name) labelParts.push(props.name);
                                                    if (props.city) labelParts.push(props.city);
                                                    if (props.country) labelParts.push(props.country);
                                                    const name = labelParts.join(', ');

                                                    const div = document.createElement('div');
                                                    div.className = 'autocomplete-suggestion';
                                                    div.style = 'padding: 10px 14px; cursor: pointer; border-bottom: 1px solid #f1f5f9; color: black; font-size: 0.85rem; font-weight: 500;';
                                                    div.innerText = name;
                                                    div.addEventListener('click', () => selectSuggestion(f));
                                                    div.addEventListener('mouseover', () => {
                                                        activeSuggestionIndex = idx;
                                                        highlightSuggestion(activeSuggestionIndex);
                                                    });
                                                    resultsBox.appendChild(div);
                                                });
                                                resultsBox.style.display = 'block';
                                            } else {
                                                resultsBox.style.display = 'none';
                                            }
                                        })
                                        .catch(err => {
                                            console.error("Autocomplete fetch error:", err);
                                            resultsBox.style.display = 'none';
                                        });
                                } catch (err) {
                                    console.error("Autocomplete debounce error:", err);
                                    resultsBox.style.display = 'none';
                                }
                            }, 300);
                        });

                        // Close autocomplete when clicked outside
                        document.addEventListener('click', (e) => {
                            if (e.target !== searchInput) {
                                resultsBox.style.display = 'none';
                            }
                        });
                    }
        });
                </script>
            </body>

            </html>