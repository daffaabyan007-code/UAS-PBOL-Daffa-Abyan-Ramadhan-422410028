<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Proteksi Keamanan Global: Memeriksa Session Login di setiap halaman yang meng-include file ini
    String currentUsername = (String) session.getAttribute("username");
    String currentRole = (String) session.getAttribute("role");
    String currentNama = (String) session.getAttribute("nama");

    // Jika user memaksa masuk tanpa login, tendang kembali ke halaman utama login
    if (currentUsername == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // PROTEKSI HAK AKSES ROLE: Membatasi Pelanggan mengakses folder khusus Admin
    String checkURI = request.getRequestURI();
    if ((checkURI.contains("/master/") || checkURI.contains("/laporan/") || checkURI.contains("admin_dashboard.jsp")) && !"admin".equalsIgnoreCase(currentRole)) {
%>
<script>
    alert("Akses Ditolak: Halaman khusus Admin!");
    window.location.href = "<%= request.getContextPath()%>/index.jsp";
</script>
<%
        return;
    }
%>
<div class="header-panel">
    <div>
        <h1 style="font-size: 22px; color: #212529; margin: 0; font-weight: 600;">Sistem Informasi Reservasi Restoran</h1>
        <small style="color: #868e96; display: inline-block; margin-top: 5px;">
            Log masuk sebagai: <strong><%= currentNama%></strong> (<span style="color: #ff6b6b; font-weight: 600;"><%= currentRole != null ? currentRole.toUpperCase() : ""%></span>)
        </small>
    </div>
    <div>
        <span class="status-badge ready" style="box-shadow: 0 2px 4px rgba(0,0,0,0.02); background: #ebfbee; color: #2b8a3e; padding: 6px 12px; border-radius: 20px; font-weight: 600; font-size: 13px;">
            ● Database Terkoneksi
        </span>
    </div>
</div>