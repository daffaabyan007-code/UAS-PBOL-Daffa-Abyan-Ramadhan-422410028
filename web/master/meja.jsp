<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // 1. PROTEKSI KEAMANAN LEVEL HALAMAN (OTORISASI)
    // Mengambil data role dari session aktif
    String roleAkses = (String) session.getAttribute("role");

    // Jika yang mencoba masuk bukan Admin (misal: Pelanggan atau belum login), langsung tendang keluar
    if (!"admin".equalsIgnoreCase(roleAkses)) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    String alert = "";

    // Proses Insert Data Meja (Create)
    if (request.getParameter("simpan") != null) {
        String noMeja = request.getParameter("nomor_meja");
        String kapasitas = request.getParameter("kapasitas");
        String status = request.getParameter("status");

        try {
            Connection conn = DatabaseConfig.getConnection();
            String query = "INSERT INTO meja (nomor_meja, kapasitas, status) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, noMeja);
            ps.setString(2, kapasitas);
            ps.setString(3, status);
            ps.executeUpdate();
            alert = "<span class='status-badge ready'>Meja baru berhasil ditambahkan!</span>";
            conn.close();
        } catch (Exception e) {
            alert = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal: " + e.getMessage() + "</span>";
        }
    }

    // Proses Delete Data Meja (Delete)
    if (request.getParameter("hapus") != null) {
        int idHapus = Integer.parseInt(request.getParameter("hapus"));
        try {
            Connection conn = DatabaseConfig.getConnection();
            String query = "DELETE FROM meja WHERE id_meja = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setInt(1, idHapus);
            ps.executeUpdate();
            alert = "<span class='status-badge ready'>Meja berhasil dihapus!</span>";
            conn.close();
        } catch (Exception e) {
            alert = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal hapus: Meja sedang digunakan dalam reservasi aktif</span>";
        }
    }

    // Fitur Pencarian Data
    String keyword = request.getParameter("search") != null ? request.getParameter("search") : "";
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Manajemen Data Meja</title>
        <link rel="stylesheet" type="text/css" href="../css/style.css">
    </head>
    <body>

        <!-- 2. MEMANGGIL KOMPONEN NAVIGASI SIDEBAR -->
        <%@include file="../includes/sidebar.jsp" %>

        <div class="main-content">

            <!-- 3. MEMANGGIL KOMPONEN GLOBAL HEADER PANEL -->
            <%@include file="../includes/header.jsp" %>

            <!-- Menampilkan Notifikasi/Alert jika ada aksi proses database -->
            <% if (!alert.isEmpty()) {%>
            <div style="margin-top: 15px; margin-bottom: 10px;"><%= alert%></div>
            <% }%>

            <!-- Form Tambah Data Meja -->
            <div style="background: white; padding: 20px; border-radius: 12px; margin-bottom: 25px; box-shadow: 0 4px 6px rgba(0,0,0,0.02); margin-top: 15px;">
                <h3>Tambah Unit Meja Baru</h3>
                <form action="meja.jsp" method="POST" style="display: grid; grid-template-columns: repeat(3, 1fr) auto; gap: 15px; margin-top: 15px; align-items: end;">
                    <div class="form-group">
                        <label>Nomor / Kode Meja</label>
                        <input type="text" name="nomor_meja" class="form-control" placeholder="Contoh: M01" required>
                    </div>
                    <div class="form-group">
                        <label>Kapasitas (Pax/Kursi)</label>
                        <input type="number" name="kapasitas" min="1" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Status Awal</label>
                        <select name="status" class="form-control">
                            <option value="Tersedia">Tersedia</option>
                            <option value="Dipesan">Dipesan</option>
                        </select>
                    </div>
                    <button type="submit" name="simpan" class="form-control" style="background:#ff6b6b; color:white; font-weight:bold; cursor:pointer; border:none;">Simpan</button>
                </form>
            </div>

            <!-- Tabel Output Data Meja -->
            <div style="background: white; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.04);">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                    <h3>Layout Meja Restoran</h3>
                    <form action="meja.jsp" method="GET">
                        <input type="text" name="search" value="<%= keyword%>" placeholder="Cari nomor meja..." class="form-control" style="width: 250px;">
                    </form>
                </div>

                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID Meja</th>
                            <th>Nomor Meja</th>
                            <th>Kapasitas Tampung</th>
                            <th>Status Meja</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Connection conn = DatabaseConfig.getConnection();
                                String sql = "SELECT * FROM meja WHERE nomor_meja LIKE ? ORDER BY nomor_meja ASC";
                                PreparedStatement ps = conn.prepareStatement(sql);
                                ps.setString(1, "%" + keyword + "%");
                                ResultSet rs = ps.executeQuery();

                                while (rs.next()) {
                                    String badgeColor = rs.getString("status").equals("Tersedia") ? "ready" : "";
                                    String customStyle = rs.getString("status").equals("Dipesan") ? "background:#fff3bf; color:#e67e22;" : "";
                        %>
                        <tr>
                            <td>#MJ-<%= rs.getInt("id_meja")%></td>
                            <td><strong><%= rs.getString("nomor_meja")%></strong></td>
                            <td><%= rs.getInt("kapasitas")%> Orang</td>
                            <td><span class="status-badge <%= badgeColor%>" style="<%= customStyle%>"><%= rs.getString("status")%></span></td>
                            <td>
                                <a href="meja.jsp?hapus=<%= rs.getInt("id_meja")%>" onclick="return confirm('Yakin ingin menghapus meja ini?')" style="color:#d9534f; text-decoration:none; font-weight:600;">Hapus</a>
                            </td>
                        </tr>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                out.print("<tr><td colspan='5'>Gagal memuat data meja: " + e.getMessage() + "</td></tr>");
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>