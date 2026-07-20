<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Mengambil path halaman aktif untuk memberikan efek class 'active' pada menu
    String uriSidebar = request.getRequestURI();

    // Validasi Efek Active: Menyala di index.jsp (Pelanggan) ATAU admin_dashboard.jsp (Admin)
    String activeDash = (uriSidebar.endsWith("index.jsp") || uriSidebar.endsWith("admin_dashboard.jsp")) ? "active" : "";

    String activePelanggan = uriSidebar.contains("/master/pelanggan.jsp") ? "active" : "";
    String activeMeja = uriSidebar.contains("/master/meja.jsp") ? "active" : "";
    String activeMenu = uriSidebar.contains("/master/menu.jsp") ? "active" : "";
    String activeReservasi = uriSidebar.contains("/transaksi/reservasi.jsp") ? "active" : "";
    String activeLaporan = uriSidebar.contains("/laporan/laporan.jsp") ? "active" : "";

    String basePath = request.getContextPath() + "/";
    String sidebarRole = (String) session.getAttribute("role");
%>
<div class="sidebar">
    <h2>Dapur Kuliner</h2>

    <!-- Link cerdas: Mengarahkan Admin ke dashboard admin, Pelanggan ke index.jsp -->
    <% if ("admin".equalsIgnoreCase(sidebarRole)) {%>
    <a href="<%= basePath%>admin_dashboard.jsp" class="<%= activeDash%>">🏠 Dashboard</a>
    <% } else {%>
    <a href="<%= basePath%>index.jsp" class="<%= activeDash%>">🏠 Dashboard</a>
    <% } %>

    <%-- HANYA DITAMPILKAN JIKA LOGIN SEBAGAI ADMIN --%>
    <% if ("admin".equalsIgnoreCase(sidebarRole)) {%>
    <a href="<%= basePath%>master/pelanggan.jsp" class="<%= activePelanggan%>">👥 Data Pelanggan</a>
    <a href="<%= basePath%>master/meja.jsp" class="<%= activeMeja%>">🪑 Manajemen Meja</a>
    <a href="<%= basePath%>master/menu.jsp" class="<%= activeMenu%>">🍔 Menu Makanan</a>
    <% }%>

    <%-- BISA DIAKSES OLEH ADMIN DAN PELANGGAN --%>
    <a href="<%= basePath%>transaksi/reservasi.jsp" class="<%= activeReservasi%>">📝 Transaksi Reservasi</a>

    <%-- HANYA DITAMPILKAN JIKA LOGIN SEBAGAI ADMIN --%>
    <% if ("admin".equalsIgnoreCase(sidebarRole)) {%>
    <a href="<%= basePath%>laporan/laporan.jsp" class="<%= activeLaporan%>">📊 Cetak Laporan</a>
    <% }%>

    <a href="<%= basePath%>logout.jsp" class="logout-btn">🚪 Keluar Sistem</a>
</div>