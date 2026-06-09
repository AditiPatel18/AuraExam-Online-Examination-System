<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${param.title} | Admin Portal</title>
    
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Custom Style CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body>

    <div class="dashboard-layout">
        <!-- Vertical Fixed Sidebar (Admin) -->
        <aside class="dashboard-sidebar" id="dashboardSidebar">
            <div class="sidebar-brand">
                <a class="d-flex align-items-center text-decoration-none text-reset" href="${pageContext.request.contextPath}/index.jsp">
                    <i class="bi bi-rocket-takeoff-fill text-primary fs-3 me-2"></i>
                    <span class="fs-4 fw-bold" style="font-family: var(--font-display);">AURA<span class="text-primary">EXAM</span> <span class="badge bg-primary text-white fs-6 py-1 px-2 ms-2">ADMIN</span></span>
                </a>
            </div>
            
            <ul class="sidebar-menu">
                <li class="sidebar-menu-item ${param.activePage == 'dashboard' ? 'active' : ''}">
                    <a href="${pageContext.request.contextPath}/admin/dashboard">
                        <i class="bi bi-speedometer2"></i>
                        <span>Dashboard</span>
                    </a>
                </li>
                <li class="sidebar-menu-item ${param.activePage == 'exams' ? 'active' : ''}">
                    <a href="${pageContext.request.contextPath}/admin/exams">
                        <i class="bi bi-journal-check"></i>
                        <span>Manage Exams</span>
                    </a>
                </li>
                <li class="sidebar-menu-item ${param.activePage == 'results' ? 'active' : ''}">
                    <a href="${pageContext.request.contextPath}/admin/results">
                        <i class="bi bi-file-earmark-bar-graph"></i>
                        <span>Candidate Results</span>
                    </a>
                </li>
                <li class="sidebar-menu-item ${param.activePage == 'users' ? 'active' : ''}">
                    <a href="${pageContext.request.contextPath}/admin/users">
                        <i class="bi bi-people-fill"></i>
                        <span>Candidate List</span>
                    </a>
                </li>
            </ul>

            <div class="sidebar-footer">
                <a href="${pageContext.request.contextPath}/auth/logout" class="btn btn-outline-danger w-100 py-2.5 d-flex align-items-center justify-content-center gap-2" style="border-radius: var(--radius-md);">
                    <i class="bi bi-box-arrow-right"></i> Log Out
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

                    <!-- Profile Info Dropdown -->
                    <div class="dropdown">
                        <button class="btn btn-outline-secondary dropdown-toggle border-color d-flex align-items-center gap-2" type="button" id="adminMenu" data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="bi bi-shield-lock text-primary fs-5"></i>
                            <span class="fw-semibold text-primary d-none d-sm-inline">${sessionScope.admin.username}</span>
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end border-color shadow" aria-labelledby="adminMenu" style="background-color: var(--bg-secondary); border-radius: var(--radius-md);">
                            <li class="px-3 py-2 border-bottom border-color">
                                <span class="d-block text-secondary small">Signed in as</span>
                                <strong class="text-primary small">${sessionScope.admin.email}</strong>
                            </li>
                            <li>
                                <a class="dropdown-item py-2 small text-danger d-flex align-items-center gap-2" href="${pageContext.request.contextPath}/auth/logout">
                                    <i class="bi bi-box-arrow-right"></i> Log Out
                                </a>
                            </li>
                        </ul>
                    </div>
                </div>
            </header>

            <!-- Content Body Area (injected from child JSPs) -->
            <div class="dashboard-content-body fade-in">
