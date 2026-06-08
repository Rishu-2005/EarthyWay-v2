<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Search Results</title>
    <link class="stylesheet" href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
    <style>
        .avatar-initials-small {
            width: 44px;
            height: 44px;
            border-radius: 8px;
            background-color: var(--color-accent);
            color: var(--color-primary-dark);
            font-weight: 800;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.95rem;
            margin-right: 12px;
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
                <h1 class="header-welcome">Find a Shared Ride</h1>
                <div class="header-actions">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn-secondary">
                        <span class="material-symbols-outlined" style="vertical-align: middle;">arrow_back</span> Back
                    </a>
                </div>
            </header>

            <div class="page-container">

                <!-- Re-search Capsule pre-populated -->
                <section class="search-capsule" style="border-radius: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.05);">
                    <form action="${pageContext.request.contextPath}/rides/search" method="GET" class="search-form">
                        <div class="search-field">
                            <span class="search-label">From</span>
                            <div class="search-input-wrapper" style="position: relative;">
                                <span class="material-symbols-outlined">location_on</span>
                                <input type="text" id="sourceInput" name="source" class="search-input" value="${searchSource}" placeholder="Leaving from..." required autocomplete="off">
                            </div>
                        </div>
                        <div class="search-field">
                            <span class="search-label">To</span>
                            <div class="search-input-wrapper" style="position: relative;">
                                <span class="material-symbols-outlined">location_on</span>
                                <input type="text" id="destinationInput" name="destination" class="search-input" value="${searchDestination}" placeholder="Going to..." required autocomplete="off">
                            </div>
                        </div>
                        <div class="search-field">
                            <span class="search-label">Date</span>
                            <div class="search-input-wrapper">
                                <span class="material-symbols-outlined">calendar_today</span>
                                <input type="date" name="date" class="search-input" value="${searchDate}" required>
                            </div>
                        </div>
                        <button type="submit" class="search-btn">
                            <span class="material-symbols-outlined">search</span>
                        </button>
                    </form>
                </section>

                <!-- Search Results -->
                <section>
                    <div class="section-header">
                        <h2 class="section-title">Available Rides Match</h2>
                    </div>

                    <c:choose>
                        <c:when test="${empty searchResults}">
                            <div class="alert-box alert-success" style="background-color: #f1f5f9; color: var(--color-text-muted); border-left-color: #94a3b8; text-align: center; padding: 40px; border-radius: 20px;">
                                <span class="material-symbols-outlined" style="font-size: 48px; color: #94a3b8; margin-bottom: 12px; display: block;">sentiment_dissatisfied</span>
                                No matching rides found for your journey.<br>
                                Try adjusting your filters or date!
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="rides-grid">
                                <c:forEach var="ride" items="${searchResults}">
                                    <div class="ride-card" style="border-radius: 20px; box-shadow: 0 4px 15px rgba(0,0,0,0.03);" onclick="window.location.href='${pageContext.request.contextPath}/rides/details?id=${ride.rideId}'">
                                        <div class="card-top">
                                            <div class="driver-info">
                                                <div class="avatar-initials-small">
                                                    <c:out value="${ride.driverName.substring(0, 1).toUpperCase()}"/>
                                                </div>
                                                <div>
                                                    <h3 class="driver-name">${ride.driverName}</h3>
                                                    <div class="driver-rating">
                                                        <span class="material-symbols-outlined" style="font-size: 14px; fill: 1; color: var(--color-yellow);">star</span>
                                                        <span>Verified Travel Buddy</span>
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
                                                <p class="node-desc">Source station</p>
                                            </div>
                                            <div class="timeline-node destination">
                                                <p class="node-title">${ride.destination}</p>
                                                <p class="node-desc">${ride.rideDate}</p>
                                            </div>
                                        </div>

                                        <div class="card-bottom">
                                            <div class="tag-list">
                                                <span class="tag-badge">EV Option Available</span>
                                                <span class="tag-badge seats">${ride.seatsAvailable} seat(s) remaining</span>
                                                <c:if test="${ride.matchScore != 0.0}">
                                                    <span class="tag-badge" style="background-color: var(--color-accent); color: var(--color-primary-dark); font-weight: bold;">
                                                        <fmt:formatNumber value="${ride.matchScore}" maxFractionDigits="0"/>% Match
                                                    </span>
                                                </c:if>
                                            </div>
                                            <span class="material-symbols-outlined arrow-btn">arrow_forward</span>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </section>

            </div>
        </main>
    </div>

    <script>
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
