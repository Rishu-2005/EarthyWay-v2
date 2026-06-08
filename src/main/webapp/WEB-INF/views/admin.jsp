<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Admin Control Panel</title>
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
                <a href="${pageContext.request.contextPath}/notifications" class="nav-item">
                    <span class="material-symbols-outlined">notifications</span>
                    <span>Notifications</span>
                </a>
                <a href="${pageContext.request.contextPath}/admin" class="nav-item active">
                    <span class="material-symbols-outlined">admin_panel_settings</span>
                    <span>Admin Panel</span>
                </a>
                <a href="${pageContext.request.contextPath}/logout" class="nav-item" style="margin-top: auto; color: #ef4444;">
                    <span class="material-symbols-outlined">logout</span>
                    <span>Log Out</span>
                </a>
            </nav>
        </aside>

        <!-- Main Panel -->
        <main class="main-panel">
            <header class="app-header">
                <h1 class="header-welcome">System Administration</h1>
                <div class="header-actions">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn-secondary">
                        <span class="material-symbols-outlined" style="vertical-align: middle;">dashboard</span> Dashboard
                    </a>
                </div>
            </header>

            <div class="page-container">

                <!-- Alert Messages -->
                <c:if test="${not empty param.success}">
                    <div class="alert-box alert-success">
                        ${param.success}
                    </div>
                </c:if>

                <!-- Users Control Section -->
                <section style="background-color: white; padding: 24px; border-radius: 24px; border: 1px solid var(--color-border);">
                    <div class="section-header">
                        <h2 class="section-title">Manage Registered Users</h2>
                    </div>

                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>User ID</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Role</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="user" items="${users}">
                                <tr>
                                    <td>#${user.userId}</td>
                                    <td><strong>${user.name}</strong></td>
                                    <td>${user.email}</td>
                                    <td>${user.phone}</td>
                                    <td>
                                        <span class="tag-badge ${user.driver ? '' : 'seats'}" 
                                              style="${user.driver ? 'background-color:#e6ffeb;color:#0fbd2c;' : 'background-color:#eff6ff;color:#3b82f6;'}">
                                            ${user.role}
                                        </span>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${user.admin}">
                                                <small style="color: var(--color-text-muted);">Admin Protected</small>
                                            </c:when>
                                            <c:otherwise>
                                                <form action="${pageContext.request.contextPath}/admin/users/delete" method="POST" style="display: inline;">
                                                    <input type="hidden" name="userId" value="${user.userId}">
                                                    <button type="submit" class="btn-secondary" style="padding: 6px 12px; font-size: 0.75rem; background-color: #fee2e2; color: #ef4444;" onclick="return confirm('Are you sure you want to delete user ${user.name}? This will cascade delete their rides and bookings.');">
                                                        Delete
                                                    </button>
                                                </form>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </section>

                <!-- Rides Control Section -->
                <section style="background-color: white; padding: 24px; border-radius: 24px; border: 1px solid var(--color-border); margin-top: 20px;">
                    <div class="section-header">
                        <h2 class="section-title">Manage Published Rides</h2>
                    </div>

                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>Ride ID</th>
                                <th>Driver</th>
                                <th>Source</th>
                                <th>Destination</th>
                                <th>Date</th>
                                <th>Seats</th>
                                <th>Fare</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="ride" items="${rides}">
                                <tr>
                                    <td>#${ride.rideId}</td>
                                    <td><strong>${ride.driverName}</strong></td>
                                    <td>${ride.source}</td>
                                    <td>${ride.destination}</td>
                                    <td>${ride.rideDate}</td>
                                    <td>${ride.seatsAvailable} seats</td>
                                    <td><fmt:formatNumber value="${ride.fare}" type="currency" currencySymbol="₹"/></td>
                                    <td>
                                        <form action="${pageContext.request.contextPath}/admin/rides/delete" method="POST" style="display: inline;">
                                            <input type="hidden" name="rideId" value="${ride.rideId}">
                                            <button type="submit" class="btn-secondary" style="padding: 6px 12px; font-size: 0.75rem; background-color: #fee2e2; color: #ef4444;" onclick="return confirm('Delete this ride? All passenger bookings on this ride will be cancelled.');">
                                                Delete
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </section>

                <!-- System Bookings Log -->
                <section style="background-color: white; padding: 24px; border-radius: 24px; border: 1px solid var(--color-border); margin-top: 20px;">
                    <div class="section-header">
                        <h2 class="section-title">System-wide Bookings Audit Log</h2>
                    </div>

                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>Booking ID</th>
                                <th>Passenger</th>
                                <th>Route</th>
                                <th>Seats Booked</th>
                                <th>Status</th>
                                <th>Booking Date</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="booking" items="${bookings}">
                                <tr>
                                    <td>#${booking.bookingId}</td>
                                    <td><strong>${booking.passengerName}</strong></td>
                                    <td>${booking.source} &rarr; ${booking.destination}</td>
                                    <td>${booking.seatsBooked} seats</td>
                                    <td>
                                        <span class="tag-badge ${booking.confirmed ? '' : 'seats'}" 
                                              style="${booking.confirmed ? 'background-color:#e6ffeb;color:#0fbd2c;' : 'background-color:#fee2e2;color:#ef4444;'}">
                                            ${booking.status}
                                        </span>
                                    </td>
                                    <td>${booking.bookedAt}</td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </section>

            </div>
        </main>
    </div>

</body>
</html>
