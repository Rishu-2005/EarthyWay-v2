<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Publish a Ride</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
    <style>
        .form-control:focus {
            outline: none;
            border-color: #13ec37;
            box-shadow: 0 0 8px rgba(19, 236, 55, 0.25);
        }
        .rule-toggle-label {
            display: flex;
            align-items: center;
            gap: 8px;
            font-weight: 700;
            font-size: 0.85rem;
            cursor: pointer;
            color: var(--color-text-main);
            background: #f8fafc;
            padding: 10px 14px;
            border-radius: 12px;
            border: 1px solid var(--color-border);
            transition: all 0.2s;
        }
        .rule-toggle-label:hover {
            border-color: #13ec37;
            background: #f0fdf4;
        }
        .rule-toggle-label input:checked + span {
            color: var(--color-primary-dark);
        }
    </style>
</head>
<body>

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
                <a href="${pageContext.request.contextPath}/logout" class="nav-item" style="margin-top: auto; color: #ef4444;">
                    <span class="material-symbols-outlined">logout</span>
                    <span>Log Out</span>
                </a>
            </nav>
        </aside>

        <!-- Main Panel -->
        <main class="main-panel">
            <header class="app-header">
                <h1 class="header-welcome">Publish an Eco-Ride</h1>
                <div class="header-actions">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn-secondary">
                        <span class="material-symbols-outlined" style="vertical-align: middle;">arrow_back</span> Back
                    </a>
                </div>
            </header>

            <div class="page-container">
                
                <div class="form-card" style="margin: 0 auto; max-width: 600px; padding: 32px; border-radius: 24px; box-shadow: 0 10px 30px rgba(0,0,0,0.05);">
                    <h2 class="form-title">Offer a Shared Ride</h2>
                    <p class="form-subtitle">Fill in the journey details. Sharing seats reduces carbon emissions!</p>

                    <c:if test="${not empty errorMessage}">
                        <div class="alert-box alert-error" style="margin-bottom: 20px;">${errorMessage}</div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/rides" method="POST" id="publishForm">
                        
                        <!-- Hidden inputs for OSRM client-side metrics -->
                        <input type="hidden" id="source_lat" name="source_lat">
                        <input type="hidden" id="source_lng" name="source_lng">
                        <input type="hidden" id="dest_lat" name="dest_lat">
                        <input type="hidden" id="dest_lng" name="dest_lng">
                        <input type="hidden" id="distance_km" name="distance_km">
                        <input type="hidden" id="route_polyline" name="route_polyline">

                        <div class="form-group">
                            <label class="form-label" for="source">Source City (Type for Suggestions)</label>
                            <input type="text" id="source" name="source" class="form-control" placeholder="Enter starting city (e.g. Delhi)" autocomplete="off" required>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label" for="destination">Destination City (Type for Suggestions)</label>
                            <input type="text" id="destination" name="destination" class="form-control" placeholder="Enter arrival city (e.g. Jaipur)" autocomplete="off" required>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="date">Departure Date & Time</label>
                            <input type="datetime-local" id="date" name="date" class="form-control" required>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                            <div class="form-group">
                                <label class="form-label" for="seats">Available Seats</label>
                                <input type="number" id="seats" name="seats_available" class="form-control" placeholder="e.g. 4" min="1" max="10" required>
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="fare">Fare Per Seat (₹)</label>
                                <input type="number" id="fare" name="fare" class="form-control" placeholder="e.g. 350" min="0" required>
                            </div>
                        </div>

                        <!-- Customizable Ride Rules / Prefs -->
                        <div class="form-group" style="margin-bottom: 24px;">
                            <label class="form-label" style="margin-bottom: 10px; display: block;">Ride Rules / Preferences</label>
                            <div style="display: flex; gap: 12px; flex-wrap: wrap;">
                                <label class="rule-toggle-label">
                                    <input type="checkbox" name="rules" value="No Smoking" style="accent-color: #13ec37; width: 16px; height: 16px;">
                                    <span>No Smoking</span>
                                </label>
                                <label class="rule-toggle-label">
                                    <input type="checkbox" name="rules" value="Pets Welcome" style="accent-color: #13ec37; width: 16px; height: 16px;">
                                    <span>Pets Welcome</span>
                                </label>
                                <label class="rule-toggle-label">
                                    <input type="checkbox" name="rules" value="Large Trunk" style="accent-color: #13ec37; width: 16px; height: 16px;">
                                    <span>Large Trunk</span>
                                </label>
                            </div>
                        </div>

                        <button type="submit" class="btn-primary form-submit-btn" style="border-radius: 16px;">
                            <span>Publish Ride</span> <span class="material-symbols-outlined">directions_car</span>
                        </button>
                    </form>
                </div>

            </div>
        </main>
    </div>

    <script>
        function initAutocomplete(inputId, latId, lngId) {
            const input = document.getElementById(inputId);
            const container = input.parentElement;
            container.style.position = 'relative';

            const list = document.createElement('div');
            list.style = 'position: absolute; top: 100%; left: 0; right: 0; background: white; border: 1px solid var(--color-border); border-radius: 12px; box-shadow: 0 8px 24px rgba(0,0,0,0.12); max-height: 200px; overflow-y: auto; z-index: 999; display: none; margin-top: 6px; border: 1px solid var(--color-border);';
            container.appendChild(list);

            let timer;
            input.addEventListener('input', () => {
                clearTimeout(timer);
                const q = input.value.trim();
                if (q.length < 3) {
                    list.style.display = 'none';
                    return;
                }

                timer = setTimeout(() => {
                    fetch(`https://photon.komoot.io/api/?q=${encodeURIComponent(q)}&limit=5`)
                        .then(r => r.json())
                        .then(data => {
                            list.innerHTML = '';
                            if (data.features && data.features.length > 0) {
                                data.features.forEach(f => {
                                    const p = f.properties;
                                    const coords = f.geometry.coordinates; // [lng, lat]
                                    const name = [p.name, p.city, p.state, p.country].filter(Boolean).join(', ');
                                    
                                    const div = document.createElement('div');
                                    div.style = 'padding: 10px 14px; cursor: pointer; color: black; font-size: 0.85rem; border-bottom: 1px solid #f1f5f9; font-weight: 500; transition: background 0.2s;';
                                    div.innerText = name;
                                    div.addEventListener('mouseover', () => div.style.backgroundColor = '#f1f5f9');
                                    div.addEventListener('mouseout', () => div.style.backgroundColor = 'transparent');
                                    div.addEventListener('click', () => {
                                        input.value = name;
                                        document.getElementById(latId).value = coords[1];
                                        document.getElementById(lngId).value = coords[0];
                                        list.style.display = 'none';
                                        calculateRoute();
                                    });
                                    list.appendChild(div);
                                });
                                list.style.display = 'block';
                            } else {
                                list.style.display = 'none';
                            }
                        })
                        .catch(err => console.error(err));
                }, 300);
            });

            document.addEventListener('click', (e) => {
                if (e.target !== input) {
                    list.style.display = 'none';
                }
            });
        }

        function calculateRoute() {
            const sLat = document.getElementById('source_lat').value;
            const sLng = document.getElementById('source_lng').value;
            const dLat = document.getElementById('dest_lat').value;
            const dLng = document.getElementById('dest_lng').value;

            if (sLat && sLng && dLat && dLng) {
                fetch(`https://router.project-osrm.org/route/v1/driving/${sLng},${sLat};${dLng},${dLat}?overview=full&geometries=geojson`)
                    .then(r => r.json())
                    .then(data => {
                        if (data.routes && data.routes.length > 0) {
                            const route = data.routes[0];
                            const distKm = (route.distance / 1000.0).toFixed(2);
                            document.getElementById('distance_km').value = distKm;
                            document.getElementById('route_polyline').value = JSON.stringify(route.geometry);
                            
                            let msg = document.getElementById('route-preview-msg');
                            if (!msg) {
                                msg = document.createElement('p');
                                msg.id = 'route-preview-msg';
                                msg.style = 'font-size: 0.8rem; color: #13ec37; font-weight: 700; margin-top: 8px; text-align: center;';
                                document.getElementById('publishForm').insertBefore(msg, document.querySelector('.form-submit-btn'));
                            }
                            msg.innerText = `Route mapped! Total Distance: ${distKm} km`;
                        }
                    })
                    .catch(err => console.error(err));
            }
        }

        // Initialize autocomplete fields
        initAutocomplete('source', 'source_lat', 'source_lng');
        initAutocomplete('destination', 'dest_lat', 'dest_lng');
    </script>
</body>
</html>
