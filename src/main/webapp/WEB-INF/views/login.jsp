<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EarthyWay | Sign In</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" />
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

    <main style="flex-grow: 1; display: flex; align-items: center; justify-content: center; padding: 20px;">
        <div class="form-card">
            <h2 class="form-title">Welcome Back</h2>
            <p class="form-subtitle">Log in to track your carbon savings and book shared rides.</p>

            <!-- Success / Error Alerts -->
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
            <c:if test="${not empty errorMessage}">
                <div class="alert-box alert-error">
                    ${errorMessage}
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/login" method="POST" id="loginForm">
                <div class="form-group">
                    <label class="form-label" for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="Enter your email" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="Enter your password" required>
                </div>

                <button type="submit" class="btn-primary form-submit-btn">
                    <span>Log In</span> <span class="material-symbols-outlined">login</span>
                </button>
            </form>

            <div style="margin-top: 20px; text-align: center;">
                <form action="${pageContext.request.contextPath}/reset-password" method="POST" style="display: inline;" id="resetForm">
                    <input type="hidden" name="email" id="resetEmail">
                    <a href="#" onclick="triggerPasswordReset()" class="section-link" style="font-size: 0.85rem;">Forgot password?</a>
                </form>
            </div>

            <div class="form-footer">
                Don't have an account? <a href="${pageContext.request.contextPath}/register">Create Account</a>
            </div>
        </div>
    </main>

    <script>
        function triggerPasswordReset() {
            const emailInput = document.getElementById('email').value;
            if(!emailInput) {
                alert("Please enter your email in the email field first, then click 'Forgot password?'.");
                return;
            }
            if(confirm("Send password reset link to " + emailInput + "?")) {
                document.getElementById('resetEmail').value = emailInput;
                document.getElementById('resetForm').submit();
            }
        }
    </script>
</body>
</html>
