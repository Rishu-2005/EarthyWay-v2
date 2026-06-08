<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Profile & EarthScore</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
    <style>
        .form-control:focus {
            outline: none;
            border-color: #13ec37;
            box-shadow: 0 0 8px rgba(19, 236, 55, 0.25);
        }
        .profile-container {
            display: grid;
            grid-template-columns: 1.2fr 2fr;
            gap: 32px;
            max-width: 1200px;
            margin: 0 auto;
        }
        .profile-card {
            background: white;
            border-radius: 24px;
            padding: 32px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.05);
            display: flex;
            flex-direction: column;
            align-items: center;
            text-align: center;
            border: 1px solid var(--color-border);
        }
        .avatar-container {
            position: relative;
            margin-bottom: 20px;
        }
        .profile-avatar-large {
            width: 120px;
            height: 120px;
            border-radius: 30px;
            object-fit: cover;
            border: 4px solid var(--color-accent);
            box-shadow: 0 8px 20px rgba(19, 236, 55, 0.15);
        }
        .avatar-initials-large {
            width: 120px;
            height: 120px;
            border-radius: 30px;
            background-color: var(--color-accent);
            color: var(--color-primary-dark);
            font-weight: 800;
            font-size: 3rem;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 4px solid var(--color-accent);
            box-shadow: 0 8px 20px rgba(19, 236, 55, 0.15);
        }
        .file-upload-input {
            position: absolute;
            bottom: 0;
            right: 0;
            background: white;
            border: 1px solid var(--color-border);
            width: 36px;
            height: 36px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
        }
        .file-upload-input input {
            display: none;
        }
        .stats-section-card {
            background: white;
            border-radius: 24px;
            padding: 32px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.05);
            border: 1px solid var(--color-border);
            margin-bottom: 32px;
        }
        .earthscore-meter {
            background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);
            border-radius: 20px;
            padding: 24px;
            border: 1px solid #bbf7d0;
            margin-bottom: 24px;
            position: relative;
            overflow: hidden;
        }
        .progress-bar-container {
            background: #e2e8f0;
            border-radius: 10px;
            height: 12px;
            width: 100%;
            margin: 16px 0 8px 0;
            overflow: hidden;
        }
        .progress-bar-fill {
            background: linear-gradient(90deg, #10b981 0%, #13ec37 100%);
            height: 100%;
            border-radius: 10px;
            transition: width 0.5s ease-out;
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
                <a href="${pageContext.request.contextPath}/profile" class="nav-item active">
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
                <h1 class="header-welcome">Profile & EcoScore</h1>
                <div class="header-actions">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn-secondary">
                        <span class="material-symbols-outlined" style="vertical-align: middle;">arrow_back</span> Dashboard
                    </a>
                </div>
            </header>

            <div class="page-container">

                <c:if test="${not empty param.success}">
                    <div class="alert-box alert-success" style="margin-bottom: 24px;">
                        ${param.success}
                    </div>
                </c:if>
                <c:if test="${not empty errorMessage}">
                    <div class="alert-box alert-error" style="margin-bottom: 24px;">
                        ${errorMessage}
                    </div>
                </c:if>

                <div class="profile-container">
                    
                    <!-- Left: Avatar, Rating & Badges -->
                    <div style="display: flex; flex-direction: column; gap: 24px;">
                        <div class="profile-card">
                            <form action="${pageContext.request.contextPath}/profile" method="POST" enctype="multipart/form-data" id="avatarForm">
                                <div class="avatar-container">
                                    <c:choose>
                                        <c:when test="${not empty sessionScope.currentUser.avatarPath}">
                                            <img src="${sessionScope.currentUser.avatarPath}" class="profile-avatar-large" alt="Avatar">
                                        </c:when>
                                        <c:otherwise>
                                            <div class="avatar-initials-large">${sessionScope.currentUser.initials}</div>
                                        </c:otherwise>
                                    </c:choose>
                                    
                                    <!-- Photo Upload Overlay Trigger -->
                                    <label class="file-upload-input">
                                        <span class="material-symbols-outlined" style="font-size: 20px; color: var(--color-primary-dark);">photo_camera</span>
                                        <input type="file" name="avatarFile" accept="image/*" onchange="document.getElementById('avatarForm').submit();">
                                    </label>
                                </div>
                                <p style="font-size: 0.7rem; color: var(--color-text-muted); margin-bottom: 8px;">Click camera icon to upload PNG/JPG up to 5MB.</p>
                            </form>

                            <h2 style="font-weight: 800; font-size: 1.5rem; color: var(--color-text-main); margin-bottom: 4px;">${sessionScope.currentUser.name}</h2>
                            <p style="font-weight: 700; color: var(--color-primary-dark); font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.5px; background: var(--color-accent); padding: 4px 12px; border-radius: 20px; display: inline-block;">
                                ${sessionScope.currentUser.role} MEMBER
                            </p>

                            <div style="border-top: 1px solid var(--color-border); width: 100%; margin-top: 20px; padding-top: 20px;">
                                <span class="co2-label" style="font-size: 0.65rem;">MEMBER RATING</span>
                                <div style="display: flex; align-items: center; justify-content: center; gap: 6px; margin-top: 6px;">
                                    <span class="material-symbols-outlined" style="color: var(--color-yellow); font-size: 24px; fill: 1;">star</span>
                                    <strong style="font-size: 1.5rem; color: var(--color-text-main);">${stats.rating}</strong>
                                </div>
                                <span style="font-size: 0.65rem; color: var(--color-text-muted); display: block; margin-top: 4px;">Live average score from trip reviews</span>
                            </div>
                        </div>

                        <!-- Eco Badges Showcase -->
                        <div class="profile-card" style="align-items: flex-start; text-align: left;">
                            <h3 style="font-weight: 800; font-size: 1.1rem; color: var(--color-primary-dark); margin-bottom: 12px; display: flex; align-items: center; gap: 6px;">
                                <span class="material-symbols-outlined" style="color: #10b981;">workspace_premium</span> Earned Badges
                            </h3>
                            <div style="display: flex; flex-direction: column; gap: 12px; width: 100%;">
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <span class="material-symbols-outlined" style="font-size: 28px; color: #10b981;">eco</span>
                                    <div>
                                        <p style="font-weight: 800; font-size: 0.8rem; color: var(--color-text-main);">Carbon Buster</p>
                                        <p style="font-size: 0.65rem; color: var(--color-text-muted);">Saved more than 20kg of CO2</p>
                                    </div>
                                </div>
                                <c:if test="${stats.earthScore >= 50}">
                                    <div style="display: flex; align-items: center; gap: 10px;">
                                        <span class="material-symbols-outlined" style="font-size: 28px; color: #fbbf24;">filter_hdr</span>
                                        <div>
                                            <p style="font-weight: 800; font-size: 0.8rem; color: var(--color-text-main);">Earthy Sapling</p>
                                            <p style="font-size: 0.65rem; color: var(--color-text-muted);">Reached EcoScore level 2</p>
                                        </div>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                    </div>

                    <!-- Right: Edit Form & EarthScore Dashboard -->
                    <div>
                        <!-- EarthScore gamified dashboard section -->
                        <div class="stats-section-card">
                            <h3 class="co2-label" style="margin-bottom: 16px;">EARTHSCORE DASHBOARD</h3>
                            
                            <!-- Dynamic Gamified Level Widget -->
                            <div class="earthscore-meter">
                                <div style="display: flex; justify-content: space-between; align-items: center;">
                                    <div>
                                        <span style="font-size: 0.7rem; color: #047857; font-weight: 800; text-transform: uppercase; letter-spacing: 1px;">ECO FRIENDLY LEVEL</span>
                                        <h4 style="font-size: 1.4rem; font-weight: 900; color: var(--color-primary-dark); margin-top: 4px;">
                                            <c:choose>
                                                <c:when test="${stats.earthScore < 50}">Level 1: Seedling 🌱</c:when>
                                                <c:when test="${stats.earthScore < 150}">Level 2: Sapling 🌿</c:when>
                                                <c:when test="${stats.earthScore < 300}">Level 3: Leafy Sprout 🍀</c:when>
                                                <c:otherwise>Level 4: Giant Oak Tree 🌳</c:otherwise>
                                            </c:choose>
                                        </h4>
                                    </div>
                                    <div style="text-align: right;">
                                        <span style="font-size: 0.75rem; color: #047857; font-weight: 800;">TOTAL SCORE</span>
                                        <p style="font-size: 1.75rem; font-weight: 900; color: var(--color-primary-dark);">${stats.earthScore} pts</p>
                                    </div>
                                </div>

                                <!-- Progress indicator -->
                                <div class="progress-bar-container">
                                    <div class="progress-bar-fill" style="width: <c:choose><c:when test="${stats.earthScore >= 100}">100%</c:when><c:otherwise>${stats.earthScore}%</c:otherwise></c:choose>;"></div>
                                </div>
                                <div style="display: flex; justify-content: space-between; font-size: 0.65rem; color: #047857; font-weight: 700;">
                                    <span>0 PTS</span>
                                    <span>NEXT REWARD AT 100 PTS</span>
                                </div>
                            </div>

                            <!-- Carbon scoring dynamic grid cards -->
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-top: 20px;">
                                <div class="driver-detail-box" style="flex-direction: column; align-items: flex-start; gap: 4px; padding: 16px;">
                                    <span class="co2-label" style="font-size: 0.6rem;">KG CO2 SAVED</span>
                                    <div style="display: flex; align-items: center; gap: 6px; font-weight: 900; font-size: 1.5rem; color: #10b981;">
                                        <span class="material-symbols-outlined">eco</span>
                                        <span>${stats.co2Saved} kg</span>
                                    </div>
                                </div>
                                <c:choose>
                                    <c:when test="${sessionScope.currentUser.driver}">
                                        <div class="driver-detail-box" style="flex-direction: column; align-items: flex-start; gap: 4px; padding: 16px;">
                                            <span class="co2-label" style="font-size: 0.6rem;">SEATS SHARED</span>
                                            <div style="display: flex; align-items: center; gap: 6px; font-weight: 900; font-size: 1.5rem; color: var(--color-primary-dark);">
                                                <span class="material-symbols-outlined">group</span>
                                                <span>${stats.seatsShared} seats</span>
                                            </div>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="driver-detail-box" style="flex-direction: column; align-items: flex-start; gap: 4px; padding: 16px;">
                                            <span class="co2-label" style="font-size: 0.6rem;">MONEY SAVED</span>
                                            <div style="display: flex; align-items: center; gap: 6px; font-weight: 900; font-size: 1.5rem; color: var(--color-primary-dark);">
                                                <span class="material-symbols-outlined">savings</span>
                                                <span>₹<fmt:formatNumber value="${stats.totalSpent * 0.4}" maxFractionDigits="0"/></span>
                                            </div>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>

                        <!-- Editable Fields Profile Form -->
                        <div class="stats-section-card">
                            <h3 class="co2-label" style="margin-bottom: 20px;">EDIT PERSONAL PROFILE</h3>
                            
                            <form action="${pageContext.request.contextPath}/profile" method="POST">
                                <div class="form-group">
                                    <label class="form-label" for="profileName">Full Name</label>
                                    <input type="text" id="profileName" name="name" class="form-control" value="${sessionScope.currentUser.name}" required>
                                </div>
                                <div class="form-group">
                                    <label class="form-label" for="profilePhone">Phone Number</label>
                                    <input type="text" id="profilePhone" name="phone" class="form-control" value="${sessionScope.currentUser.phone}" required>
                                </div>

                                <!-- Driver specific Vehicle details update (inside profile) -->
                                <c:if test="${sessionScope.currentUser.driver}">
                                    <div style="border-top: 1px solid var(--color-border); margin-top: 24px; padding-top: 24px;">
                                        <h4 style="font-weight: 800; font-size: 0.9rem; color: var(--color-primary-dark); margin-bottom: 16px; display: flex; align-items: center; gap: 6px;">
                                            <span class="material-symbols-outlined">directions_car</span> Edit Vehicle Information
                                        </h4>
                                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 12px;">
                                            <div class="form-group" style="margin-bottom: 0;">
                                                <label class="form-label" for="upMake">Vehicle Make</label>
                                                <input type="text" id="upMake" name="vehicleMake" class="form-control" value="${vehicle.make}" required>
                                            </div>
                                            <div class="form-group" style="margin-bottom: 0;">
                                                <label class="form-label" for="upModel">Model</label>
                                                <input type="text" id="upModel" name="vehicleModel" class="form-control" value="${vehicle.model}" required>
                                            </div>
                                        </div>
                                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 12px;">
                                            <div class="form-group" style="margin-bottom: 0;">
                                                <label class="form-label" for="upColor">Color</label>
                                                <input type="text" id="upColor" name="vehicleColor" class="form-control" value="${vehicle.color}" required>
                                            </div>
                                            <div class="form-group" style="margin-bottom: 0;">
                                                <label class="form-label" for="upFuel">Fuel Type</label>
                                                <select id="upFuel" name="vehicleFuelType" class="form-control">
                                                    <option value="EV" ${vehicle.fuelType == 'EV' ? 'selected' : ''}>EV (Electric)</option>
                                                    <option value="Hybrid" ${vehicle.fuelType == 'Hybrid' ? 'selected' : ''}>Hybrid</option>
                                                    <option value="Petrol" ${vehicle.fuelType == 'Petrol' ? 'selected' : ''}>Petrol</option>
                                                    <option value="Diesel" ${vehicle.fuelType == 'Diesel' ? 'selected' : ''}>Diesel</option>
                                                </select>
                                            </div>
                                        </div>
                                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 0;">
                                            <div class="form-group" style="margin-bottom: 0;">
                                                <label class="form-label" for="upPlate">License Plate</label>
                                                <input type="text" id="upPlate" name="vehiclePlate" class="form-control" value="${vehicle.plate}" required>
                                            </div>
                                            <div class="form-group" style="margin-bottom: 0;">
                                                <label class="form-label" for="upSeats">Seats</label>
                                                <input type="number" id="upSeats" name="vehicleSeats" class="form-control" value="${vehicle.totalSeats}" min="1" max="10" required>
                                            </div>
                                        </div>
                                        <div class="form-group" style="margin-top: 12px; margin-bottom: 0;">
                                            <label class="form-label" for="upTrunk">Trunk Size</label>
                                            <select id="upTrunk" name="vehicleTrunk" class="form-control">
                                                <option value="Medium" ${vehicle.trunkSize == 'Medium' ? 'selected' : ''}>Medium</option>
                                                <option value="Small" ${vehicle.trunkSize == 'Small' ? 'selected' : ''}>Small</option>
                                                <option value="Large" ${vehicle.trunkSize == 'Large' ? 'selected' : ''}>Large</option>
                                            </select>
                                        </div>
                                    </div>
                                </c:if>

                                <button type="submit" class="btn-primary form-submit-btn" style="border-radius: 16px; margin-top: 24px;">
                                    <span>Save Profile Changes</span> <span class="material-symbols-outlined">save</span>
                                </button>
                            </form>
                        </div>

                        <!-- Received Ratings/Reviews logs -->
                        <div class="stats-section-card">
                            <h3 class="co2-label" style="margin-bottom: 20px;">TRAVEL BUDDY REVIEWS</h3>
                            <c:choose>
                                <c:when test="${not empty ratings}">
                                    <div style="display: flex; flex-direction: column; gap: 16px;">
                                        <c:forEach var="r" items="${ratings}">
                                            <div class="driver-detail-box" style="align-items: flex-start; flex-direction: column; padding: 16px;">
                                                <div style="display: flex; justify-content: space-between; width: 100%; align-items: center; margin-bottom: 8px;">
                                                    <p style="font-weight: 800; font-size: 0.85rem; color: var(--color-text-main);">${r.raterName}</p>
                                                    <div style="display: flex; align-items: center; gap: 4px;">
                                                        <span class="material-symbols-outlined" style="color: var(--color-yellow); font-size: 14px; fill: 1;">star</span>
                                                        <strong style="font-size: 0.85rem; color: var(--color-text-main);">${r.score} / 5</strong>
                                                    </div>
                                                </div>
                                                <p style="font-size: 0.8rem; color: var(--color-text-muted); font-style: italic;">"${r.comment}"</p>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <p style="text-align: center; color: var(--color-text-muted); font-size: 0.85rem; padding: 24px 0;">No reviews received yet. Share some rides to get rated!</p>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                </div>

            </div>
        </main>
    </div>

</body>
</html>
