<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String alert = "";

    // Proses Insert Data (Create)
    if (request.getParameter("simpan") != null) {
        String nama = request.getParameter("nama");
        String telepon = request.getParameter("telepon");
        String email = request.getParameter("email");

        try {
            Connection conn = DatabaseConfig.getConnection();
            String query = "INSERT INTO pelanggan (nama, telepon, email) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, nama);
            ps.setString(2, telepon);
            ps.setString(3, email);
            ps.executeUpdate();
            alert = "<span class='status-badge ready'>Data berhasil disimpan!</span>";
            conn.close();
        } catch (Exception e) {
            alert = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal: " + e.getMessage() + "</span>";
        }
    }

    // Proses Delete Data (Delete)
    if (request.getParameter("hapus") != null) {
        int idHapus = Integer.parseInt(request.getParameter("hapus"));
        try {
            Connection conn = DatabaseConfig.getConnection();
            String query = "DELETE FROM pelanggan WHERE id_pelanggan = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setInt(1, idHapus);
            ps.executeUpdate();
            alert = "<span class='status-badge ready'>Data berhasil dihapus!</span>";
            conn.close();
        } catch (Exception e) {
            alert = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal hapus: Relasi data aktif</span>";
        }
    }

    // Fitur Pencarian Data
    String keyword = request.getParameter("search") != null ? request.getParameter("search") : "";
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Manajemen Data Pelanggan</title>
        <link rel="stylesheet" type="text/css" href="../css/style.css">
    </head>
    <body>

        <!-- 1. MEMANGGIL KOMPONEN NAVIGASI SIDEBAR -->
        <%@include file="../includes/sidebar.jsp" %>

        <div class="main-content">

            <!-- 2. MEMANGGIL KOMPONEN VALIDASI LOGIN & HEADER PANEL -->
            <%@include file="../includes/header.jsp" %>

            <!-- Menampilkan Notifikasi/Alert jika ada aksi proses database -->
            <% if (!alert.isEmpty()) {%>
            <div style="margin-bottom: 20px;"><%= alert%></div>
            <% }%>

            <!-- Form Tambah Data (Create/Validasi Sederhana HTML5) -->
            <div style="background: white; padding: 20px; border-radius: 12px; margin-bottom: 25px; box-shadow: 0 4px 6px rgba(0,0,0,0.02);">
                <h3>Tambah Pelanggan Baru</h3>
                <form action="pelanggan.jsp" method="POST" style="display: grid; grid-template-columns: repeat(3, 1fr) auto; gap: 15px; margin-top: 15px; align-items: end;">
                    <div class="form-group">
                        <label>Nama Lengkap</label>
                        <input type="text" name="nama" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Nomor Telepon</label>
                        <input type="tel" name="telepon" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label>Surel / Email</label>
                        <input type="email" name="email" class="form-control">
                    </div>
                    <button type="submit" name="simpan" class="form-control" style="background:#ff6b6b; color:white; font-weight:bold; cursor:pointer; border:none;">Simpan</button>
                </form>
            </div>

            <!-- Tabel Output Data + Fitur Pencarian -->
            <div style="background: white; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.04);">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                    <h3>Daftar Member Restoran</h3>
                    <form action="pelanggan.jsp" method="GET">
                        <input type="text" name="search" value="<%= keyword%>" placeholder="Cari nama pelanggan..." class="form-control" style="width: 250px;">
                    </form>
                </div>

                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nama Pelanggan</th>
                            <th>Telepon</th>
                            <th>Email</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Connection conn = DatabaseConfig.getConnection();
                                String sql = "SELECT * FROM pelanggan WHERE nama LIKE ? ORDER BY id_pelanggan DESC";
                                PreparedStatement ps = conn.prepareStatement(sql);
                                ps.setString(1, "%" + keyword + "%");
                                ResultSet rs = ps.executeQuery();

                                while (rs.next()) {
                        %>
                        <tr>
                            <td><%= rs.getInt("id_pelanggan")%></td>
                            <td><strong><%= rs.getString("nama")%></strong></td>
                            <td><%= rs.getString("telepon")%></td>
                            <td><%= rs.getString("email") != null ? rs.getString("email") : "-"%></td>
                            <td>
                                <a href="pelanggan.jsp?hapus=<%= rs.getInt("id_pelanggan")%>" onclick="return confirm('Yakin ingin menghapus data ini?')" style="color:#d9534f; text-decoration:none; font-weight:600;">Hapus</a>
                            </td>
                        </tr>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                out.print("<tr><td colspan='5'>Gagal memuat data: " + e.getMessage() + "</td></tr>");
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>