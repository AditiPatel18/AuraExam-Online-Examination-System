<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${param.title} | AuraExam</title>
    
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Custom Style CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body>

    <div class="dashboard-layout">
        <!-- Vertical Fixed Sidebar -->
        <aside class="dashboard-sidebar" id="dashboardSidebar">
            <div class="sidebar-brand">
                <a class="d-flex align-items-center text-decoration-none text-reset" href="${pageContext.request.contextPath}/index.jsp">
                    <i class="bi bi-rocket-takeoff-fill text-primary fs-3 me-2"></i>
                    <span class="fs-4 fw-bold" style="font-family: var(--font-display);">AURA<span class="text-primary">EXAM</span></span>
                </a>
            </div>
            
            <ul class="sidebar-menu">
                <li class="sidebar-menu-item ${param.activePage == 'dashboard' ? 'active' : ''}">
                    <a href="${pageContext.request.contextPath}/user/dashboard">
                        <i class="bi bi-grid-fill"></i>
                        <span>Dashboard</span>
                    </a>
                </li>
                <li class="sidebar-menu-item ${param.activePage == 'profile' ? 'active' : ''}">
                    <a href="${pageContext.request.contextPath}/user/profile">
                        <i class="bi bi-person-bounding-box"></i>
                        <span>My Profile</span>
                    </a>
                </li>
            </ul>

            <div class="sidebar-footer">
                <a href="${pageContext.request.contextPath}/auth/logout" class="btn btn-outline-danger w-100 py-2.5 d-flex align-items-center justify-content-center gap-2" style="border-radius: var(--radius-md);">
                    <i class="bi bi-box-arrow-right"></i> Sign Out
                </a>
            </div>
        </aside>

        <!-- Right Side Main Content Wrapper -->
        <div class="dashboard-main-content">
            <!-- Top Sticky Header -->
            <header class="top-nav-bar">
                <div class="d-flex align-items-center">
                    <!-- Mobile Sidebar Toggle -->
                    <button class="btn btn-outline-secondary border-color d-lg-none me-3" id="sidebarToggle" type="button">
                        <i class="bi bi-list fs-4"></i>
                    </button>
                    <h4 class="fw-bold mb-0 text-primary d-none d-sm-block" style="font-family: var(--font-display);">${param.title}</h4>
                </div>

                <div class="d-flex align-items-center gap-3">
                    <!-- Theme Switcher -->
                    <button id="theme-toggle" class="theme-toggle-btn" title="Toggle Theme" type="button">
                        <i class="bi bi-sun-fill text-warning"></i>
                    </button>

                    <!-- User Dropdown Menu -->
                    <div class="dropdown">
                        <button class="btn btn-outline-secondary dropdown-toggle border-color d-flex align-items-center gap-2" type="button" id="userMenu" data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="bi bi-person-circle text-primary fs-5"></i>
                            <span class="fw-semibold text-primary d-none d-sm-inline">${sessionScope.user.name}</span>
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end border-color shadow" aria-labelledby="userMenu" style="background-color: var(--bg-secondary); border-radius: var(--radius-md);">
                            <li class="px-3 py-2 border-bottom border-color">
                                <span class="d-block text-secondary small">Signed in as</span>
                                <strong class="text-primary small">${sessionScope.user.email}</strong>
                            </li>
                            <li>
                                <a class="dropdown-item py-2 small d-flex align-items-center gap-2" href="${pageContext.request.contextPath}/user/profile">
                                    <i class="bi bi-gear-fill"></i> Profile Settings
                                </a>
                            </li>
                            <li>
                                <a class="dropdown-item py-2 small text-danger d-flex align-items-center gap-2" href="${pageContext.request.contextPath}/auth/logout">
                                    <i class="bi bi-box-arrow-right"></i> Sign Out
                                </a>
                            </li>
                        </ul>
                    </div>
                </div>
            </header>

            <!-- Content Body Area (injected from child JSPs) -->
            <div class="dashboard-content-body fade-in">
