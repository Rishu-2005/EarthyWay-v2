# EarthyWay 🌱

**EarthyWay (EcoRideShare)** is a modern Java-based carpooling and ride-sharing platform designed to promote eco-friendly travel. By connecting drivers with empty seats to passengers traveling the same route, EarthyWay helps users "Travel Greener, Spend Less" while actively tracking CO2 savings.

## 🚀 Features

- **User Roles:** Distinct experiences for Drivers and Passengers.
- **Ride Management:** Publish rides, search for available routes (From, To, Date), and book seats.
- **Eco-Tracking:** Dynamic carbon saving calculations displayed on the user dashboard.
- **Modern UI:** A beautiful, responsive fluid layout featuring glassmorphic designs, custom eco-themed color palettes, and interactive components.
- **Secure Authentication:** Password hashing using BCrypt.

## 🛠️ Tech Stack

- **Backend:** Java 23, Jakarta Servlet API 6.0, JSP, JSTL
- **Frontend:** HTML, CSS (Custom Design System with Inter/Plus Jakarta Sans), JavaScript
- **Database:** MySQL
- **Build Tool:** Apache Maven
- **Server:** Apache Tomcat 11 (or equivalent Servlet 6.0 container)

## 💻 Local Setup Instructions

Follow these steps to set up and run the EarthyWay platform on your local machine (Windows, macOS, or Linux).

### Prerequisites

Ensure you have the following installed on your system:
1. **Java Development Kit (JDK) 23**
2. **Apache Maven** (for dependency management and building)
3. **MySQL Server** (running locally)
4. **Apache Tomcat 11** (for deployment)

### 1. Database Configuration
1. Open your MySQL server and create a new database:
   ```sql
   CREATE DATABASE earthyway_db;
   ```
2. Update the database connection credentials (username/password) within the project's Database connection class or DAO configurations to match your local MySQL setup.

### 2. Build the Project
Open your terminal, navigate to the root directory of the project (where the `pom.xml` is located), and run:

```bash
mvn clean install
```
This command will download all required dependencies and package the application into a `.war` file located in the `target/` directory.

### 3. Deploy to Tomcat
1. Locate the built `.war` file: `target/earthyway.war`.
2. Copy `earthyway.war` into the `webapps/` folder of your Apache Tomcat installation directory.
3. Start the Tomcat server:
   - **Windows:** Run `bin/startup.bat`
   - **macOS/Linux:** Run `sh bin/startup.sh`

### 4. Access the Application
Once Tomcat has successfully started and deployed the application, open your web browser and navigate to:
```text
http://localhost:8080/earthyway
```

## 🎨 Design System
EarthyWay utilizes a custom design system heavily featuring modern CSS properties like glassmorphism, fluid layouts, and a vibrant green eco-themed palette. For detailed UI guidelines, refer to the [DESIGN.md](DESIGN.md) file.
