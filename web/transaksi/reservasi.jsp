<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Cek session login dasar
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // CATATAN: Deklarasi currentRole dan currentNama di sini DIHAPUS 
    // karena sudah dideklarasikan di dalam includes/header.jsp agar tidak bentrok.
    String msg = "";

    // Aksi Submit Transaksi Input Baru
    if (request.getParameter("buat_reservasi") != null) {
        String inputNama = request.getParameter("nama_pemesan");
        String idMeja = request.getParameter("id_meja");
        String tanggal = request.getParameter("tanggal");
        String jam = request.getParameter("jam");
        String tamu = request.getParameter("tamu");

        try {
            Connection conn = DatabaseConfig.getConnection();
            conn.setAutoCommit(false);

            int idPelanggan = 0;
            PreparedStatement psFind = conn.prepareStatement("SELECT id_pelanggan FROM pelanggan WHERE nama = ?");
            psFind.setString(1, inputNama.trim());
            ResultSet rsFind = psFind.executeQuery();

            if (rsFind.next()) {
                idPelanggan = rsFind.getInt("id_pelanggan");
            } else {
                PreparedStatement psIns = conn.prepareStatement("INSERT INTO pelanggan (nama, email, telepon) VALUES (?, '-', '-')", Statement.RETURN_GENERATED_KEYS);
                psIns.setString(1, inputNama.trim());
                psIns.executeUpdate();
                ResultSet rsKeys = psIns.getGeneratedKeys();
                if (rsKeys.next()) {
                    idPelanggan = rsKeys.getInt(1);
                }
            }

            if (idPelanggan > 0) {
                // 1. Insert data transaksi ke tabel reservasi
                String sqlRes = "INSERT INTO reservasi (id_pelanggan, id_meja, tanggal_reservasi, jam_reservasi, jumlah_tamu, status_reservasi) VALUES (?, ?, ?, ?, ?, 'Dikonfirmasi')";
                PreparedStatement psRes = conn.prepareStatement(sqlRes);
                psRes.setInt(1, idPelanggan);
                psRes.setString(2, idMeja);
                psRes.setString(3, tanggal);
                psRes.setString(4, jam);
                psRes.setString(5, tamu);
                psRes.executeUpdate();

                conn.commit();
                msg = "<span class='status-badge ready'>Reservasi Meja Berhasil Dibuat!</span>";
            } else {
                msg = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal Transaksi: Identitas pelanggan tidak valid.</span>";
            }
            conn.close();
        } catch (Exception e) {
            msg = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal Transaksi: " + e.getMessage() + "</span>";
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Transaksi Reservasi</title>
        <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/style.css">
    </head>
    <body>

        <!-- MEMANGGIL KOMPONEN NAVIGASI SIDEBAR TERPUSAT -->
        <%@include file="../includes/sidebar.jsp" %>

        <div class="main-content">

            <!-- MEMANGGIL KOMPONEN GLOBAL HEADER PANEL -->
            <!-- Variabel currentRole dan currentNama lahir dari file include di bawah ini -->
            <%@include file="../includes/header.jsp" %>

            <!-- Menampilkan Notifikasi/Alert jika ada aksi proses database -->
            <% if (!msg.isEmpty()) {%>
            <div style="margin-top: 15px; margin-bottom: 10px;"><%= msg%></div>
            <% }%>

            <div style="background: white; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.04); display: grid; grid-template-columns: 350px 1fr; gap: 30px; margin-top: 15px;">

                <!-- PANEL KIRI: ENTRI TRANSAKSI DENGAN PATH ACTION DINAMIS -->
                <form action="${pageContext.request.contextPath}/transaksi/reservasi.jsp" method="POST">
                    <h3>Input Reservasi Baru</h3>
                    <br>

                    <div class="form-group">
                        <label>Nama Pemesan</label>
                        <input type="text" name="nama_pemesan" class="form-control" value="<%= (currentNama != null) ? currentNama : ""%>" required placeholder="Masukkan nama pemesan">
                    </div>

                    <div class="form-group">
                        <label>Pilih Meja</label>
                        <select name="id_meja" class="form-control" required>
                            <option value="">-- Pilih Nomor Meja --</option>
                            <%
                                try {
                                    Connection conn = DatabaseConfig.getConnection();
                                    ResultSet rs = conn.createStatement().executeQuery("SELECT id_meja, nomor_meja, kapasitas FROM meja");
                                    while (rs.next()) {
                                        out.print("<option value='" + rs.getInt("id_meja") + "'>" + rs.getString("nomor_meja") + " (Cap: " + rs.getInt("kapasitas") + " Pax)</option>");
                                    }
                                    conn.close();
                                } catch (Exception e) {
                                }
                            %>
                        </select>
                    </div>

                    <div class="form-group">
                        <label>Tanggal Booking</label>
                        <input type="date" name="tanggal" class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label>Jam Kedatangan</label>
                        <input type="time" name="jam" class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label>Jumlah Tamu</label>
                        <input type="number" name="tamu" min="1" max="20" class="form-control" required>
                    </div>

                    <% if ("admin".equalsIgnoreCase(currentRole)) { %>
                    <button type="submit" name="buat_reservasi" class="form-control" style="background:#ff6b6b; color:white; font-weight:bold; cursor:pointer; border:none; margin-top:10px;">Validasi & Daftarkan Booking</button>
                    <% } else { %>
                    <button type="submit" name="buat_reservasi" class="form-control" style="background:#51cf66; color:white; font-weight:bold; cursor:pointer; border:none; margin-top:10px;">🚀 Kirim Permohonan Booking</button>
                    <% }%>
                </form>

                <!-- PANEL KANAN: JURNAL LOG KONDISIONAL BERDASARKAN ROLE -->
                <div>
                    <h3><%= "admin".equalsIgnoreCase(currentRole) ? "Jurnal Log Aktif Seluruh Reservasi" : "Riwayat Reservasi Saya"%></h3>
                    <br>
                    <table class="data-table" style="font-size: 14px;">
                        <thead>
                            <tr>
                                <th>Pelanggan</th>
                                <th>No Meja</th>
                                <th>Jadwal Resto</th>
                                <th>Pax</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                try {
                                    Connection conn = DatabaseConfig.getConnection();
                                    String sql = "";
                                    PreparedStatement psLog = null;

                                    if ("admin".equalsIgnoreCase(currentRole)) {
                                        sql = "SELECT r.*, p.nama, m.nomor_meja FROM reservasi r "
                                                + "JOIN pelanggan p ON r.id_pelanggan = p.id_pelanggan "
                                                + "JOIN meja m ON r.id_meja = m.id_meja ORDER BY r.id_reservasi DESC";
                                        psLog = conn.prepareStatement(sql);
                                    } else {
                                        sql = "SELECT r.*, p.nama, m.nomor_meja FROM reservasi r "
                                                + "JOIN pelanggan p ON r.id_pelanggan = p.id_pelanggan "
                                                + "JOIN meja m ON r.id_meja = m.id_meja WHERE p.nama = ? ORDER BY r.id_reservasi DESC";
                                        psLog = conn.prepareStatement(sql);
                                        psLog.setString(1, currentNama);
                                    }

                                    ResultSet rs = psLog.executeQuery();
                                    boolean adaData = false;
                                    while (rs.next()) {
                                        adaData = true;
                                        String statusRes = rs.getString("status_reservasi");
                                        String badgeStyle = "Dikonfirmasi".equalsIgnoreCase(statusRes)
                                                ? "style='background:#ebfbee; color:#2b8a3e; padding:4px 8px; border-radius:4px; font-weight:600;'"
                                                : "style='background:#fff4e6; color:#fd7e14; padding:4px 8px; border-radius:4px; font-weight:600;'";
                            %>
                            <tr>
                                <td><%= rs.getString("nama")%></td>
                                <td><strong><%= rs.getString("nomor_meja")%></strong></td>
                                <td><%= rs.getDate("tanggal_reservasi")%> @ <%= rs.getTime("jam_reservasi")%></td>
                                <td><%= rs.getInt("jumlah_tamu")%> Pax</td>
                                <td><span <%= badgeStyle%>><%= statusRes.toUpperCase()%></span></td>
                            </tr>
                            <%
                                    }
                                    if (!adaData) {
                                        out.print("<tr><td colspan='5' style='text-align:center; color:#adb5bd;'>Belum ada data riwayat transaksi.</td></tr>");
                                    }
                                    conn.close();
                                } catch (Exception e) {
                                    out.print("<tr><td colspan='5' style='color:#e03131; padding:10px;'>Gagal memuat log data: " + e.getMessage() + "</td></tr>");
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </body>
</html>