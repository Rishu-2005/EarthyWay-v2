<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Create Account</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
    <style>
        .vehicle-section {
            background-color: #f8fafc;
            border: 1px solid var(--color-border);
            border-radius: 16px;
            padding: 20px;
            margin-bottom: 20px;
            display: none;
            animation: fadeIn 0.3s ease-in-out;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .form-control:focus {
            outline: none;
            border-color: #13ec37;
            box-shadow: 0 0 8px rgba(19, 236, 55, 0.25);
        }
    </style>
</head>
<body style="display: flex; flex-direction: column; min-height: 100vh;">

    <!-- Public Header -->
    <header class="public-header">
        <a href="${pageContext.request.contextPath}/" class="logo-container" style="margin-bottom: 0;">
            <div class="logo-icon">
                <span class="material-symbols-outlined">eco</span>
            </div>
            <span class="logo-text">EarthyWay</span>
        </a>
    </header>

    <main style="flex-grow: 1; display: flex; align-items: center; justify-content: center; padding: 40px 20px;">
        <div class="form-card" style="max-width: 580px; width: 100%; box-shadow: 0 10px 30px rgba(0,0,0,0.05); border-radius: 24px;">
            <h2 class="form-title">Join EarthyWay</h2>
            <p class="form-subtitle">Register to host shared rides or book eco-friendly trips.</p>

            <c:if test="${not empty errorMessage}">
                <div class="alert-box alert-error" style="margin-bottom: 20px;">
                    ${errorMessage}
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/register" method="POST" id="registerForm">
                
                <div class="form-group">
                    <label class="form-label">I want to join as</label>
                    <div class="role-pill-container">
                        <input type="radio" id="rolePassenger" name="role" value="PASSENGER" class="role-pill-input" checked>
                        <label for="rolePassenger" class="role-pill-label">Passenger</label>
                        
                        <input type="radio" id="roleDriver" name="role" value="DRIVER" class="role-pill-input">
                        <label for="roleDriver" class="role-pill-label">Driver</label>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label" for="name">Full Name</label>
                    <input type="text" id="name" name="name" class="form-control" placeholder="Enter your full name" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="name@example.com" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="phone">Phone Number</label>
                    <input type="text" id="phone" name="phone" class="form-control" placeholder="e.g. +91 98765 43210" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="Create secure password" required>
                </div>

                <!-- Driver Specific Vehicle Details Block -->
                <div id="vehicleDetailsBlock" class="vehicle-section">
                    <h3 style="font-weight: 800; font-size: 1rem; color: var(--color-primary-dark); margin-bottom: 12px; display: flex; align-items: center; gap: 6px;">
                        <span class="material-symbols-outlined">directions_car</span> Vehicle Credentials
                    </h3>
                    <p style="font-size: 0.75rem; color: var(--color-text-muted); margin-bottom: 16px;">Validate that drivers cannot publish rides without an active vehicle record.</p>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 12px;">
                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="vMake">Vehicle Make</label>
                            <input type="text" id="vMake" name="vehicleMake" class="form-control" placeholder="e.g. Tata">
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="vModel">Model</label>
                            <input type="text" id="vModel" name="vehicleModel" class="form-control" placeholder="e.g. Nexon EV">
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 12px;">
                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="vColor">Color</label>
                            <input type="text" id="vColor" name="vehicleColor" class="form-control" placeholder="e.g. Emerald Green">
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="vFuel">Fuel Type</label>
                            <select id="vFuel" name="vehicleFuelType" class="form-control">
                                <option value="EV">EV (Electric)</option>
                                <option value="Hybrid">Hybrid</option>
                                <option value="Petrol">Petrol</option>
                                <option value="Diesel">Diesel</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group" style="margin-bottom: 12px;">
                        <label class="form-label" for="vPlate">License Plate</label>
                        <input type="text" id="vPlate" name="vehiclePlate" class="form-control" placeholder="e.g. DL 3C AY 4321">
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 0;">
                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="vSeats">Total Seats</label>
                            <input type="number" id="vSeats" name="vehicleSeats" class="form-control" value="4" min="1" max="10">
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="vTrunk">Trunk Size</label>
                            <select id="vTrunk" name="vehicleTrunk" class="form-control">
                                <option value="Medium">Medium</option>
                                <option value="Small">Small</option>
                                <option value="Large">Large</option>
                            </select>
                        </div>
                    </div>
                </div>

                <button type="submit" class="btn-primary form-submit-btn" style="border-radius: 16px;">
                    <span>Create Account</span> <span class="material-symbols-outlined">how_to_reg</span>
                </button>
            </form>

            <div class="form-footer">
                Already have an account? <a href="${pageContext.request.contextPath}/login">Log In</a>
            </div>
        </div>
    </main>

    <script>
        // Toggle vehicle details based on chosen role pill
        document.querySelectorAll('input[name="role"]').forEach(radio => {
            radio.addEventListener('change', (e) => {
                const block = document.getElementById('vehicleDetailsBlock');
                if (e.target.value === 'DRIVER') {
                    block.style.display = 'block';
                    block.querySelectorAll('input[type="text"]').forEach(el => el.setAttribute('required', 'true'));
                } else {
                    block.style.display = 'none';
                    block.querySelectorAll('input[type="text"]').forEach(el => el.removeAttribute('required'));
                }
            });
        });
    </script>
</body>
</html>
