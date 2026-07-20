<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Laporan Manajerial Reservasi Restoran</title>
        <link rel="stylesheet" type="text/css" href="../css/style.css">
        <style>
            @media print {
                .sidebar, .btn-print {
                    display: none !important;
                }
                .main-content {
                    padding: 0;
                    width: 100%;
                }
                body {
                    background: white;
                }
            }
        </style>
    </head>
    <body>
        <div class="sidebar">
            <h2>Dapur Kuliner</h2>
            <a href="../index.jsp">🏠 Dashboard</a>
            <a href="../master/pelanggan.jsp">👥 Data Pelanggan</a>
            <a href="../master/meja.jsp">🪑 Manajemen Meja</a>
            <a href="../master/menu.jsp">🍔 Menu Makanan</a>
            <a href="../transaksi/reservasi.jsp">📝 Transaksi Reservasi</a>
            <a href="laporan.jsp" class="active">📊 Cetak Laporan</a>
            <a href="../logout.jsp" class="logout-btn">🚪 Keluar Sistem</a>
        </div>

        <div class="main-content">
            <div class="header-panel">
                <h2>📊 Ringkasan Laporan Penjualan & Reservasi</h2>
                <button onclick="window.print()" class="btn-print" style="padding:10px 20px; background:#4dadf7; color:white; border:none; border-radius:6px; font-weight:bold; cursor:pointer;">🖨️ Cetak / Print PDF</button>
            </div>

            <div style="background: white; padding: 40px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.04);">
                <div style="text-align: center; margin-bottom: 30px; border-bottom: 3px double #333; padding-bottom: 20px;">
                    <h1>LAPORAN RUMAH MAKAN DAPUR KULINER</h1>
                    <p>Data Rekapitulasi Pemesanan Tempat dan Log Reservasi Aktif</p>
                </div>

                <table class="data-table">
                    <thead>
                        <tr>
                            <th>No Dokumen</th>
                            <th>Nama Pelanggan</th>
                            <th>Nomor Meja</th>
                            <th>Tanggal Reservasi</th>
                            <th>Jumlah Pengunjung</th>
                            <th>Status Transaksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Connection conn = DatabaseConfig.getConnection();
                                String sql = "SELECT r.*, p.nama, m.nomor_meja FROM reservasi r "
                                        + "JOIN pelanggan p ON r.id_pelanggan = p.id_pelanggan "
                                        + "JOIN meja m ON r.id_meja = m.id_meja";
                                ResultSet rs = conn.createStatement().executeQuery(sql);
                                while (rs.next()) {
                        %>
                        <tr>
                            <td>RSV-00<%= rs.getInt("id_reservasi")%></td>
                            <td><%= rs.getString("nama")%></td>
                            <td>Meja <%= rs.getString("nomor_meja")%></td>
                            <td><%= rs.getDate("tanggal_reservasi")%></td>
                            <td><%= rs.getInt("jumlah_tamu")%> Kursi</td>
                            <td><strong><%= rs.getString("status_reservasi")%></strong></td>
                        </tr>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                out.print("<tr><td colspan='6'>Error memuat data laporan</td></tr>");
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>