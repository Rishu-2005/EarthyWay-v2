<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
    <style>
        .avatar-initials-small {
            width: 40px;
            height: 40px;
            border-radius: 12px;
            background-color: var(--color-accent);
            color: var(--color-primary-dark);
            font-weight: 800;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.95rem;
        }
        .search-input:focus {
            outline: none;
            border-color: #13ec37;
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
                <a href="${pageContext.request.contextPath}/dashboard" class="nav-item active">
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

            <div class="sidebar-co2-card">
                <div class="co2-icon">
                    <span class="material-symbols-outlined">psychology</span>
                </div>
                <p class="co2-label">CO2 SAVED</p>
                <p class="co2-value">${stats.co2Saved} kg</p>
            </div>
        </aside>

        <!-- Main Panel -->
        <main class="main-panel">
            
            <!-- Sticky Header -->
            <header class="app-header">
                <h1 class="header-welcome">Welcome back, ${sessionScope.currentUser.name}!</h1>
                <div class="header-actions">
                    <c:if test="${sessionScope.currentUser.driver or sessionScope.currentUser.admin}">
                        <a href="${pageContext.request.contextPath}/rides" class="btn-primary" style="border-radius: 12px; padding: 10px 20px;">
                            <span class="material-symbols-outlined">add</span> Publish a Ride
                        </a>
                    </c:if>
                    <a href="${pageContext.request.contextPath}/profile" class="avatar-wrapper" style="text-decoration: none;">
                        <c:choose>
                            <c:when test="${not empty sessionScope.currentUser.avatarPath}">
                                <img src="${sessionScope.currentUser.avatarPath}" alt="Profile" class="avatar-img">
                            </c:when>
                            <c:otherwise>
                                <div class="avatar-initials-small">${sessionScope.currentUser.initials}</div>
                            </c:otherwise>
                        </c:choose>
                        <div class="avatar-status"></div>
                    </a>
                </div>
            </header>

            <div class="page-container">

                <!-- Success / Error Banner Alerts -->
                <c:if test="${not empty param.success}">
                    <div class="alert-box alert-success">
                        ${param.success}
                    </div>
                </c:if>
                <c:if test="${not empty param.error}">
                    <div class="alert-box alert-error">
                        ${param.error}
                    </div>
                </c:if>

                <!-- Dynamic Capsule Search Bar (using OpenFreeMap Nominatim / Photon in the future) -->
                <section class="search-capsule" style="border-radius: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.05);">
                    <form action="${pageContext.request.contextPath}/rides/search" method="GET" class="search-form">
                        <div class="search-field">
                            <span class="search-label">From</span>
                            <div class="search-input-wrapper" style="position: relative;">
                                <span class="material-symbols-outlined">location_on</span>
                                <input type="text" id="sourceInput" name="source" class="search-input" placeholder="Leaving from..." required autocomplete="off">
                            </div>
                        </div>
                        <div class="search-field">
                            <span class="search-label">To</span>
                            <div class="search-input-wrapper" style="position: relative;">
                                <span class="material-symbols-outlined">location_on</span>
                                <input type="text" id="destinationInput" name="destination" class="search-input" placeholder="Going to..." required autocomplete="off">
                            </div>
                        </div>
                        <div class="search-field">
                            <span class="search-label">Date</span>
                            <div class="search-input-wrapper">
                                <span class="material-symbols-outlined">calendar_today</span>
                                <input type="date" name="date" class="search-input" required>
                            </div>
                        </div>
                        <button type="submit" class="search-btn">
                            <span class="material-symbols-outlined">search</span>
                        </button>
                    </form>
                </section>

                <!-- Conditionally Render Passenger vs. Driver Lists -->
                <c:choose>
                    <c:when test="${sessionScope.currentUser.driver}">
                        <!-- Driver Dashboard View -->
                        <section>
                            <div class="section-header">
                                <h2 class="section-title">My Published Rides</h2>
                            </div>
                            
                            <c:choose>
                                <c:when test="${empty myRides}">
                                    <div class="alert-box alert-success" style="background-color: #f1f5f9; color: var(--color-text-muted); border-left-color: #94a3b8;">
                                        You haven't published any rides yet. Share a ride today to build your earth rating!
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="rides-grid">
                                        <c:forEach var="ride" items="${myRides}">
                                            <div class="ride-card" style="border-radius: 20px; box-shadow: 0 4px 15px rgba(0,0,0,0.03);" onclick="window.location.href='${pageContext.request.contextPath}/rides/details?id=${ride.rideId}'">
                                                <div class="card-top">
                                                    <div class="driver-info">
                                                        <c:choose>
                                                            <c:when test="${not empty sessionScope.currentUser.avatarPath}">
                                                                <img src="${sessionScope.currentUser.avatarPath}" alt="Avatar" class="driver-avatar">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <div class="avatar-initials-small" style="width: 44px; height: 44px; margin-right: 12px; border-radius: 8px;">${sessionScope.currentUser.initials}</div>
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <div>
                                                            <h3 class="driver-name">${ride.driverName}</h3>
                                                            <div class="driver-rating">
                                                                <span class="material-symbols-outlined" style="font-size: 14px; fill: 1; color: var(--color-yellow);">star</span>
                                                                <span>${stats.rating}</span>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <div class="card-fare">
                                                        <span class="fare-value"><fmt:formatNumber value="${ride.fare}" type="currency" currencySymbol="₹"/></span>
                                                        <span class="fare-label">per seat</span>
                                                    </div>
                                                </div>

                                                <div class="route-timeline">
                                                    <div class="timeline-node">
                                                        <p class="node-title">${ride.source}</p>
                                                        <p class="node-desc">Leaving soon</p>
                                                    </div>
                                                    <div class="timeline-node destination">
                                                        <p class="node-title">${ride.destination}</p>
                                                        <p class="node-desc">${ride.rideDate}</p>
                                                    </div>
                                                </div>

                                                <div class="card-bottom">
                                                    <div class="tag-list">
                                                        <span class="tag-badge">EV / Eco-Ride</span>
                                                        <span class="tag-badge seats">${ride.seatsAvailable} seats remaining</span>
                                                    </div>
                                                    <span class="material-symbols-outlined arrow-btn">arrow_forward</span>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </section>

                        <!-- Passenger Bookings on Driver's Rides -->
                        <section style="margin-top: 30px;">
                            <div class="section-header">
                                <h2 class="section-title">Passenger Bookings on My Rides</h2>
                            </div>
                            <c:choose>
                                <c:when test="${empty passengerBookings}">
                                    <div class="alert-box alert-success" style="background-color: #f1f5f9; color: var(--color-text-muted); border-left-color: #94a3b8;">
                                        No bookings have been placed on your rides yet.
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div style="background-color: white; border-radius: 24px; border: 1px solid var(--color-border); overflow: hidden; box-shadow: 0 10px 30px rgba(0,0,0,0.03);">
                                        <table class="admin-table">
                                            <thead>
                                                <tr>
                                                    <th>Passenger</th>
                                                    <th>Route</th>
                                                    <th>Departure</th>
                                                    <th>Seats Booked</th>
                                                    <th>Status</th>
                                                    <th>Actions</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="booking" items="${passengerBookings}">
                                                    <tr>
                                                        <td>
                                                            <strong>${booking.passengerName}</strong><br>
                                                            <small class="text-muted">${booking.passengerPhone}</small>
                                                        </td>
                                                        <td>${booking.source} &rarr; ${booking.destination}</td>
                                                        <td>${booking.rideDate}</td>
                                                        <td>${booking.seatsBooked} seat(s)</td>
                                                        <td>
                                                            <span class="tag-badge ${booking.confirmed ? '' : 'seats'}" 
                                                                  style="${booking.confirmed ? 'background-color:#e6ffeb;color:#0fbd2c;' : 'background-color:#fee2e2;color:#ef4444;'}">
                                                                ${booking.status}
                                                            </span>
                                                        </td>
                                                        <td>
                                                            <c:if test="${booking.confirmed}">
                                                                <form action="${pageContext.request.contextPath}/bookings/cancel" method="POST" style="display:inline;">
                                                                    <input type="hidden" name="bookingId" value="${booking.bookingId}">
                                                                    <button type="submit" class="btn-secondary" style="padding: 6px 12px; font-size: 0.75rem; background-color: #fee2e2; color: #ef4444; border-radius: 8px;" onclick="return confirm('Cancel this passenger booking?');">
                                                                        Cancel Booking
                                                                    </button>
                                                                </form>
                                                            </c:if>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </section>
                    </c:when>

                    <c:otherwise>
                        <!-- Passenger Dashboard View -->
                        <section>
                            <div class="section-header">
                                <h2 class="section-title">My Booked Rides</h2>
                            </div>
                            
                            <c:choose>
                                <c:when test="${empty myBookings}">
                                    <div class="alert-box alert-success" style="background-color: #f1f5f9; color: var(--color-text-muted); border-left-color: #94a3b8;">
                                        You don't have any booked rides. Try using the search bar above to book an eco-friendly ride!
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="rides-grid">
                                        <c:forEach var="booking" items="${myBookings}">
                                            <div class="ride-card" style="border-radius: 20px; box-shadow: 0 4px 15px rgba(0,0,0,0.03);" onclick="window.location.href='${pageContext.request.contextPath}/rides/details?id=${booking.rideId}'">
                                                <div class="card-top">
                                                    <div class="driver-info">
                                                        <div class="avatar-initials-small" style="width: 44px; height: 44px; margin-right: 12px; border-radius: 8px;">D</div>
                                                        <div>
                                                            <h3 class="driver-name">${booking.driverName}</h3>
                                                            <div class="driver-rating">
                                                                <span class="material-symbols-outlined" style="font-size: 14px; fill: 1; color: var(--color-yellow);">star</span>
                                                                <span>Travel Buddy</span>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <div class="card-fare">
                                                        <span class="fare-value"><fmt:formatNumber value="${booking.fare}" type="currency" currencySymbol="₹"/></span>
                                                        <span class="fare-label">per seat</span>
                                                    </div>
                                                </div>

                                                <div class="route-timeline">
                                                    <div class="timeline-node">
                                                        <p class="node-title">${booking.source}</p>
                                                        <p class="node-desc">Departing soon</p>
                                                    </div>
                                                    <div class="timeline-node destination">
                                                        <p class="node-title">${booking.destination}</p>
                                                        <p class="node-desc">${booking.rideDate}</p>
                                                    </div>
                                                </div>

                                                <div class="card-bottom">
                                                    <div class="tag-list">
                                                        <span class="tag-badge" style="${booking.confirmed ? 'background-color:#e6ffeb;color:#0fbd2c;' : 'background-color:#fee2e2;color:#ef4444;'}">
                                                            ${booking.status}
                                                        </span>
                                                        <span class="tag-badge seats">${booking.seatsBooked} seat(s) booked</span>
                                                    </div>
                                                    
                                                    <!-- Travel Buddy Review/Rating Action Triggers -->
                                                    <c:if test="${booking.confirmed}">
                                                        <div style="display: flex; gap: 8px; align-items: center;" onclick="event.stopPropagation();">
                                                            <button class="btn-primary" style="padding: 6px 12px; font-size: 0.75rem; border-radius: 8px;" onclick="showRatingModal(${booking.rideId});">
                                                                Rate Buddy
                                                            </button>
                                                            <form action="${pageContext.request.contextPath}/bookings/cancel" method="POST" style="margin:0;">
                                                                <input type="hidden" name="bookingId" value="${booking.bookingId}">
                                                                <button type="submit" class="btn-secondary" style="padding: 6px 12px; font-size: 0.75rem; background-color: #fee2e2; color: #ef4444; border-radius: 8px;" onclick="return confirm('Cancel this booked ride?');">
                                                                    Cancel
                                                                </button>
                                                            </form>
                                                        </div>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </section>
                    </c:otherwise>
                </c:choose>

                <!-- Quick Stats Board -->
                <section style="margin-top: 30px;">
                    <div class="section-header">
                        <h2 class="section-title">Quick Stats</h2>
                    </div>
                    <div class="stats-grid">
                        <div class="stat-card">
                            <div class="stat-icon rides">
                                <span class="material-symbols-outlined">directions_car</span>
                            </div>
                            <div>
                                <p class="stat-label">Rides ${sessionScope.currentUser.driver ? 'Hosted' : 'Taken'}</p>
                                <p class="stat-value">${stats.totalRides}</p>
                            </div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-icon money">
                                <span class="material-symbols-outlined">payments</span>
                            </div>
                            <div>
                                <p class="stat-label">Total ${sessionScope.currentUser.driver ? 'Earned' : 'Spent'}</p>
                                <p class="stat-value">
                                    <fmt:formatNumber value="${sessionScope.currentUser.driver ? stats.totalEarned : stats.totalSpent}" type="currency" currencySymbol="₹"/>
                                </p>
                            </div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-icon rating">
                                <span class="material-symbols-outlined">star</span>
                            </div>
                            <div>
                                <p class="stat-label">User Rating</p>
                                <p class="stat-value">${stats.rating}</p>
                            </div>
                        </div>
                        <!-- Dynamic EarthScore points in quick stats -->
                        <div class="stat-card" style="cursor: pointer;" onclick="window.location.href='${pageContext.request.contextPath}/profile';">
                            <div class="stat-icon eco" style="background-color: #e6ffeb; color: #10b981;">
                                <span class="material-symbols-outlined">eco</span>
                            </div>
                            <div>
                                <p class="stat-label">EarthScore</p>
                                <p class="stat-value" style="color: #10b981;">${stats.earthScore} pts</p>
                            </div>
                        </div>
                    </div>
                </section>

            </div>
        </main>
    </div>

    <!-- Rating Modal Widget for Passengers to Rate Drivers/Travel Buddies -->
    <div id="ratingModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 9999; align-items: center; justify-content: center;">
        <div class="form-card" style="max-width: 450px; background: white; border-radius: 24px; padding: 32px; box-shadow: 0 10px 40px rgba(0,0,0,0.15);">
            <h2 style="font-weight: 800; font-size: 1.25rem; color: var(--color-primary-dark); margin-bottom: 8px;">Rate Your Travel Buddy</h2>
            <p style="font-size: 0.75rem; color: var(--color-text-muted); margin-bottom: 20px;">Review your passenger/driver buddy. Ratings impact EarthScore status directly.</p>
            
            <form action="${pageContext.request.contextPath}/submit-rating" method="POST">
                <input type="hidden" id="modalRideId" name="rideId">
                
                <div class="form-group">
                    <label class="form-label" for="modalScore">Rating Score (1 to 5 Stars)</label>
                    <select id="modalScore" name="score" class="form-control" style="font-weight: 700;">
                        <option value="5">⭐⭐⭐⭐⭐ (5 - Perfect Travel Buddy!)</option>
                        <option value="4">⭐⭐⭐⭐ (4 - Very Good)</option>
                        <option value="3">⭐⭐⭐ (3 - Average)</option>
                        <option value="2">⭐⭐ (2 - Poor experience)</option>
                        <option value="1">⭐ (1 - Unacceptable)</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 24px;">
                    <label class="form-label" for="modalComment">Comments / Review Description</label>
                    <textarea id="modalComment" name="comment" class="form-control" placeholder="Share your experience with this buddy..." rows="3" required style="resize: none; border-radius: 12px; font-family: inherit; font-size: 0.85rem; padding: 12px;"></textarea>
                </div>

                <div style="display: flex; gap: 12px;">
                    <button type="submit" class="btn-primary" style="flex-grow: 1; border-radius: 12px;">Submit Rating</button>
                    <button type="button" class="btn-secondary" style="border-radius: 12px;" onclick="hideRatingModal();">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function showRatingModal(rideId) {
            document.getElementById('modalRideId').value = rideId;
            document.getElementById('ratingModal').style.display = 'flex';
        }
        function hideRatingModal() {
            document.getElementById('ratingModal').style.display = 'none';
        }

        // Live location autocomplete using Photon komoot geocoder
        function initAutocomplete(inputId) {
            const input = document.getElementById(inputId);
            if (!input) return;
            const container = input.parentElement;
            container.style.position = 'relative';

            const list = document.createElement('div');
            list.className = 'autocomplete-dropdown';
            list.style = 'position: absolute; top: 100%; left: 0; right: 0; background: white; border: 1px solid var(--color-border); border-radius: 12px; box-shadow: 0 8px 24px rgba(0,0,0,0.12); max-height: 200px; overflow-y: auto; z-index: 999; display: none; margin-top: 6px;';
            container.appendChild(list);

            let debounceTimer;
            let activeSuggestionIndex = -1;
            let currentSuggestions = [];

            const highlightSuggestion = (index) => {
                const items = list.querySelectorAll('.autocomplete-suggestion');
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
                const labelParts = [];
                if (props.name) labelParts.push(props.name);
                if (props.city) labelParts.push(props.city);
                if (props.country) labelParts.push(props.country);
                const nameLabel = labelParts.join(', ');

                input.value = nameLabel;
                list.style.display = 'none';
                activeSuggestionIndex = -1;
            };

            input.addEventListener('keydown', (e) => {
                const items = list.querySelectorAll('.autocomplete-suggestion');
                if (list.style.display === 'block' && items.length > 0) {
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
                        list.style.display = 'none';
                        input.blur();
                    }
                }
            });

            input.addEventListener('input', () => {
                clearTimeout(debounceTimer);
                const query = input.value.trim();
                if (query.length < 3) {
                    list.style.display = 'none';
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
                                list.innerHTML = '';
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
                                        div.style = 'padding: 10px 14px; cursor: pointer; border-bottom: 1px solid #f1f5f9; color: black; font-size: 0.85rem; font-weight: 500; text-align: left;';
                                        div.innerText = name;
                                        div.addEventListener('click', () => selectSuggestion(f));
                                        div.addEventListener('mouseover', () => {
                                            activeSuggestionIndex = idx;
                                            highlightSuggestion(activeSuggestionIndex);
                                        });
                                        list.appendChild(div);
                                    });
                                    list.style.display = 'block';
                                } else {
                                    list.style.display = 'none';
                                }
                            })
                            .catch(err => {
                                console.error("Autocomplete fetch error:", err);
                                list.style.display = 'none';
                            });
                    } catch (err) {
                        console.error("Autocomplete debounce error:", err);
                        list.style.display = 'none';
                    }
                }, 300);
            });

            document.addEventListener('click', (e) => {
                if (e.target !== input) {
                    list.style.display = 'none';
                }
            });
        }

        document.addEventListener("DOMContentLoaded", () => {
            initAutocomplete('sourceInput');
            initAutocomplete('destinationInput');
        });
    </script>
</body>
</html>
