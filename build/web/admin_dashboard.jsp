<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Proteksi halaman: pastikan hanya Admin yang bisa akses
    String roleAkses = (String) session.getAttribute("role");
    if (!"admin".equalsIgnoreCase(roleAkses)) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    // Inisialisasi variabel statistik
    int totalPelanggan = 0;
    int totalMeja = 0;
    int totalMenu = 0;
    int reservasiAktif = 0;

    try {
        Connection conn = DatabaseConfig.getConnection();

        // 1. Hitung Total Pelanggan
        ResultSet rsPel = conn.createStatement().executeQuery("SELECT COUNT(*) FROM pelanggan");
        if (rsPel.next()) {
            totalPelanggan = rsPel.getInt(1);
        }

        // 2. Hitung Total Meja
        ResultSet rsMeja = conn.createStatement().executeQuery("SELECT COUNT(*) FROM meja");
        if (rsMeja.next()) {
            totalMeja = rsMeja.getInt(1);
        }

        // 3. Hitung Total Menu Makanan
        ResultSet rsMenu = conn.createStatement().executeQuery("SELECT COUNT(*) FROM menu"); // Sesuaikan nama tabel menumu jika berbeda
        if (rsMenu.next()) {
            totalMenu = rsMenu.getInt(1);
        }

        // 4. Hitung Reservasi Aktif/Dikonfirmasi
        ResultSet rsRes = conn.createStatement().executeQuery("SELECT COUNT(*) FROM reservasi WHERE status_reservasi = 'Dikonfirmasi'");
        if (rsRes.next()) {
            reservasiAktif = rsRes.getInt(1);
        }

        conn.close();
    } catch (Exception e) {
        // Abaikan atau log error jika ada tabel yang belum siap
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Panel Monitoring Utama Admin</title>
        <link rel="stylesheet" type="text/css" href="css/style.css">
        <style>
            .cards-container {
                display: grid;
                grid-template-columns: repeat(4, 1fr);
                gap: 20px;
                margin-top: 20px;
                margin-bottom: 30px;
            }
            .stat-card {
                background: white;
                padding: 20px;
                border-radius: 12px;
                box-shadow: 0 4px 12px rgba(0,0,0,0.03);
                border-left: 5px solid #ff6b6b;
                transition: transform 0.2s;
            }
            .stat-card:hover {
                transform: translateY(-3px);
            }
            .stat-card h4 {
                margin: 0;
                color: #868e96;
                font-size: 14px;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }
            .stat-card h2 {
                margin: 10px 0 0 0;
                color: #212529;
                font-size: 28px;
                font-weight: bold;
            }
        </style>
    </head>
    <body>
        <!-- Memanggil Navigasi Terpusat -->
        <%@include file="includes/sidebar.jsp" %>

        <div class="main-content">
            <!-- Memanggil Header Terpusat -->
            <%@include file="includes/header.jsp" %>

            <div style="margin-top: 20px;">
                <h2 style="color: #333; margin-bottom: 5px;">📊 Panel Monitoring Utama Admin</h2>
                <p style="color: #666; margin: 0;">Melihat ringkasan data operasional dan mengontrol seluruh alur transaksi restoran secara global.</p>
            </div>

            <!-- GRID STATISTIK DENGAN CARD MODERN -->
            <div class="cards-container">
                <div class="stat-card" style="border-left-color: #4dadf7;">
                    <h4>👥 Total Pelanggan</h4>
                    <h2><%= totalPelanggan%> Orang</h2>
                </div>
                <div class="stat-card" style="border-left-color: #51cf66;">
                    <h4>🪑 Unit Meja Resto</h4>
                    <h2><%= totalMeja%> Meja</h2>
                </div>
                <div class="stat-card" style="border-left-color: #fcc419;">
                    <h4>🍔 Varian Menu</h4>
                    <h2><%= totalMenu%> Item</h2>
                </div>
                <div class="stat-card" style="border-left-color: #ff6b6b;">
                    <h4>📝 Booking Aktif</h4>
                    <h2><%= reservasiAktif%> Antrean</h2>
                </div>
            </div>

            <!-- TABEL ANTREAN GLOBAL RESERVASI HARI INI -->
            <div style="background: white; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.04);">
                <h3 style="margin-top: 0; margin-bottom: 15px;">📅 Antrean Live Reservasi Terkini</h3>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Pelanggan</th>
                            <th>No Meja</th>
                            <th>Jadwal Resto</th>
                            <th>Pax</th>
                            <th>Status Sistem</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Connection conn = DatabaseConfig.getConnection();
                                String sql = "SELECT r.*, p.nama, m.nomor_meja FROM reservasi r "
                                        + "JOIN pelanggan p ON r.id_pelanggan = p.id_pelanggan "
                                        + "JOIN meja m ON r.id_meja = m.id_meja ORDER BY r.id_reservasi DESC LIMIT 5";
                                ResultSet rs = conn.createStatement().executeQuery(sql);
                                boolean adaData = false;
                                while (rs.next()) {
                                    adaData = true;
                        %>
                        <tr>
                            <td><%= rs.getString("nama")%></td>
                            <td><strong><%= rs.getString("nomor_meja")%></strong></td>
                            <td><%= rs.getDate("tanggal_reservasi")%> @ <%= rs.getTime("jam_reservasi")%></td>
                            <td><%= rs.getInt("jumlah_tamu")%> Pax</td>
                            <td><span class="status-badge ready"><%= rs.getString("status_reservasi").toUpperCase()%></span></td>
                        </tr>
                        <%
                                }
                                if (!adaData) {
                                    out.print("<tr><td colspan='5' style='text-align:center; color:#adb5bd; padding:20px;'>Belum ada aktivitas transaksi reservasi masuk.</td></tr>");
                                }
                                conn.close();
                            } catch (Exception e) {
                                out.print("<tr><td colspan='5'>Gagal memuat log data: " + e.getMessage() + "</td></tr>");
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>