<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Mengambil session role dari header.jsp atau session langsung
    String checkRole = (String) session.getAttribute("role");

    // Keamanan Cerdas: Jika Admin masuk ke index.jsp, langsung lempar ke dashboard khususnya
    if ("admin".equalsIgnoreCase(checkRole)) {
        response.sendRedirect(request.getContextPath() + "/admin_dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Dashboard Pelanggan - Dapur Kuliner</title>
        <!-- Menggunakan Path Dinamis agar aset CSS termuat dengan aman -->
        <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/style.css">
    </head>
    <body>
        <!-- Memanggil Navigasi Terpusat -->
        <%@include file="includes/sidebar.jsp" %>

        <div class="main-content">
            <!-- Memanggil Header Terpusat (Proteksi session user ada di sini) -->
            <%@include file="includes/header.jsp" %>

            <!-- TAMPILAN UTAMA: DASHBOARD KHUSUS PELANGGAN -->
            <div style="background: linear-gradient(135deg, #ff6b6b, #ff8787); color: white; padding: 30px; border-radius: 12px; margin-bottom: 25px; box-shadow: 0 4px 15px rgba(255,107,107,0.2); margin-top: 15px;">
                <h2 style="margin: 0; font-size: 26px;">Halo, <%= currentNama%>! ✨</h2>
                <p style="margin: 10px 0 0 0; opacity: 0.9;">Selamat datang di layanan reservasi online Dapur Kuliner. Nikmati kemudahan memesan meja makan favorit Anda tanpa perlu mengantre.</p>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 25px;">
                <div style="background: white; padding: 20px; border-radius: 12px; box-shadow: 0 4px 6px rgba(0,0,0,0.02); border-left: 5px solid #4dadf7;">
                    <h4 style="margin: 0; color: #868e96; font-size: 14px; text-transform: uppercase;">Status Akun Anda</h4>
                    <h3 style="margin: 10px 0 0 0; color: #212529; font-size: 20px; font-weight: 600;">👑 Member Reguler Aktif</h3>
                </div>
                <div style="background: white; padding: 20px; border-radius: 12px; box-shadow: 0 4px 6px rgba(0,0,0,0.02); border-left: 5px solid #51cf66; display: flex; flex-direction: column; justify-content: center;">
                    <h4 style="margin: 0; color: #868e96; font-size: 14px; text-transform: uppercase;">Ingin Menikmati Hidangan?</h4>
                    <a href="${pageContext.request.contextPath}/transaksi/reservasi.jsp" style="display: inline-block; margin-top: 8px; color: #ff6b6b; font-weight: bold; text-decoration: none; font-size: 15px;">Buat Reservasi Meja Baru &rarr;</a>
                </div>
            </div>

            <!-- Bagian Riwayat Reservasi Personal -->
            <div style="background: white; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.04);">
                <h3 style="margin-top: 0; margin-bottom: 15px;">📅 Riwayat Pemesanan Meja Anda</h3>
                <table class="data-table" style="font-size: 14px;">
                    <thead>
                        <tr>
                            <th>ID Booking</th>
                            <th>No Meja</th>
                            <th>Jadwal Makan</th>
                            <th>Jumlah Tamu</th>
                            <th>Status Reservasi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                java.sql.Connection conn = com.restoran.config.DatabaseConfig.getConnection();

                                // Perbaikan Query: Mencari data berdasarkan nama pelanggan dari session (lebih aman dari error kolom username)
                                String sql = "SELECT r.*, m.nomor_meja FROM reservasi r "
                                        + "JOIN pelanggan p ON r.id_pelanggan = p.id_pelanggan "
                                        + "JOIN meja m ON r.id_meja = m.id_meja "
                                        + "WHERE p.nama = ? ORDER BY r.id_reservasi DESC";

                                java.sql.PreparedStatement ps = conn.prepareStatement(sql);
                                ps.setString(1, currentNama); // Menggunakan nama dari session
                                java.sql.ResultSet rs = ps.executeQuery();

                                boolean adaData = false;
                                while (rs.next()) {
                                    adaData = true;
                                    String status = rs.getString("status_reservasi");
                                    String badgeStyle = "Dikonfirmasi".equalsIgnoreCase(status)
                                            ? "style='background:#ebfbee; color:#2b8a3e; padding:4px 10px; border-radius:20px; font-weight:600; font-size:12px;'"
                                            : "style='background:#fff4e6; color:#fd7e14; padding:4px 10px; border-radius:20px; font-weight:600; font-size:12px;'";
                        %>
                        <tr>
                            <td>#RSV-<%= rs.getInt("id_reservasi")%></td>
                            <td><strong><%= rs.getString("nomor_meja")%></strong></td>
                            <td><%= rs.getDate("tanggal_reservasi")%> @ <%= rs.getTime("jam_reservasi")%></td>
                            <td><%= rs.getInt("jumlah_tamu")%> Orang</td>
                            <td><span <%= badgeStyle%>><%= status.toUpperCase()%></span></td>
                        </tr>
                        <%
                                }
                                if (!adaData) {
                                    out.print("<tr><td colspan='5' style='text-align:center; color:#adb5bd; padding:30px;'>Anda belum memiliki riwayat aktivitas transaksi reservasi.</td></tr>");
                                }
                                conn.close();
                            } catch (Exception e) {
                                out.print("<tr><td colspan='5' style='color:#e03131; padding:15px;'>Gagal memuat riwayat data: " + e.getMessage() + "</td></tr>");
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>