<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Notifications</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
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
                <a href="${pageContext.request.contextPath}/notifications" class="nav-item active">
                    <span class="material-symbols-outlined">notifications</span>
                    <span>Notifications</span>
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
                <h1 class="header-welcome">Notifications</h1>
                <div class="header-actions">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn-secondary">
                        <span class="material-symbols-outlined" style="vertical-align: middle;">arrow_back</span> Back
                    </a>
                </div>
            </header>

            <div class="page-container">
                
                <section>
                    <div class="section-header">
                        <h2 class="section-title">In-App Alerts</h2>
                    </div>

                    <c:choose>
                        <c:when test="${empty notifications}">
                            <div class="alert-box alert-success" style="background-color: #f1f5f9; color: var(--color-text-muted); border-left-color: #94a3b8; text-align: center; padding: 40px;">
                                <span class="material-symbols-outlined" style="font-size: 48px; color: #94a3b8; margin-bottom: 12px; display: block;">notifications_off</span>
                                You have no notifications at this time.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="notif" items="${notifications}">
                                <div class="notification-item ${notif.read ? '' : 'unread'}">
                                    <c:if test="${not notif.read}">
                                        <div class="notification-dot"></div>
                                    </c:if>
                                    <div class="notification-msg">
                                        ${notif.message}
                                    </div>
                                    <span class="notification-time">
                                        ${notif.createdAt}
                                    </span>
                                </div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </section>

            </div>
        </main>
    </div>

</body>
</html>
