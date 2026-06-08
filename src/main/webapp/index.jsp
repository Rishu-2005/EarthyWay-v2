<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Travel Greener, Spend Less</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
</head>
<body>

    <!-- Public Header -->
    <header class="public-header">
        <div class="logo-container" style="margin-bottom: 0;">
            <div class="logo-icon">
                <span class="material-symbols-outlined">eco</span>
            </div>
            <span class="logo-text">EarthyWay</span>
        </div>
        <div class="header-actions">
            <c:choose>
                <c:when test="${not empty sessionScope.currentUser}">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn-primary">
                        <span class="material-symbols-outlined">dashboard</span> Dashboard
                    </a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login" class="btn-secondary">Log In</a>
                    <a href="${pageContext.request.contextPath}/register" class="btn-primary">Sign Up</a>
                </c:otherwise>
            </c:choose>
        </div>
    </header>

    <!-- Hero Section -->
    <main class="hero-section">
        <div class="hero-text-container">
            <h1 class="hero-headline">Travel <span>Greener</span>,<br>Spend Less.</h1>
            <p class="hero-desc">
                EarthyWay is a modern, community-driven carpooling and ride-sharing platform that helps you reduce carbon emissions, share travel fares, and connect with verified eco-conscious travelers.
            </p>
            <div style="display: flex; gap: 16px;">
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <a href="${pageContext.request.contextPath}/dashboard" class="btn-primary" style="padding: 16px 40px; font-size: 1rem;">
                            Go to Dashboard <span class="material-symbols-outlined">arrow_forward</span>
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/register" class="btn-primary" style="padding: 16px 40px; font-size: 1rem;">
                            Share a Ride <span class="material-symbols-outlined">directions_car</span>
                        </a>
                        <a href="${pageContext.request.contextPath}/login" class="btn-secondary" style="padding: 16px 40px; font-size: 1rem; display: flex; align-items: center; justify-content: center;">
                            Find a Ride
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
        <div class="hero-image-container">
            <img class="hero-image" src="https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?auto=format&fit=crop&q=80&w=1200" alt="Carpool Sharing travel greener">
        </div>
    </main>

</body>
</html>
