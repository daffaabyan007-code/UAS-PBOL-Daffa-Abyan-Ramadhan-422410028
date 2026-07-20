<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    String alert = "";

    // Proses Insert Data Menu (Create)
    if (request.getParameter("simpan") != null) {
        String namaMenu = request.getParameter("nama_menu");
        String harga = request.getParameter("harga");
        String idKategori = request.getParameter("id_kategori");

        try {
            Connection conn = DatabaseConfig.getConnection();
            String query = "INSERT INTO menu (nama_menu, harga, id_kategori) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, namaMenu);
            ps.setString(2, harga);
            ps.setString(3, idKategori);
            ps.executeUpdate();
            alert = "<span class='status-badge ready'>Menu kuliner berhasil ditambahkan!</span>";
            conn.close();
        } catch (Exception e) {
            alert = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal: " + e.getMessage() + "</span>";
        }
    }

    // Proses Delete Data Menu (Delete)
    if (request.getParameter("hapus") != null) {
        int idHapus = Integer.parseInt(request.getParameter("hapus"));
        try {
            Connection conn = DatabaseConfig.getConnection();
            String query = "DELETE FROM menu WHERE id_menu = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setInt(1, idHapus);
            ps.executeUpdate();
            alert = "<span class='status-badge ready'>Menu berhasil dihapus!</span>";
            conn.close();
        } catch (Exception e) {
            alert = "<span class='status-badge' style='background:#fff0f6; color:#e03131;'>Gagal hapus data menu</span>";
        }
    }

    // Fitur Pencarian Data
    String keyword = request.getParameter("search") != null ? request.getParameter("search") : "";
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Manajemen Menu Makanan</title>
        <link rel="stylesheet" type="text/css" href="../css/style.css">
    </head>
    <body>
        <div class="sidebar">
            <h2>Dapur Kuliner</h2>
            <a href="../index.jsp">🏠 Dashboard</a>
            <a href="pelanggan.jsp">👥 Data Pelanggan</a>
            <a href="meja.jsp">🪑 Manajemen Meja</a>
            <a href="menu.jsp" class="active">🍔 Menu Makanan</a>
            <a href="../transaksi/reservasi.jsp">📝 Transaksi Reservasi</a>
            <a href="../laporan/laporan.jsp">📊 Cetak Laporan</a>
            <a href="../logout.jsp" class="logout-btn">🚪 Keluar Sistem</a>
        </div>

        <div class="main-content">
            <div class="header-panel">
                <h2>🍔 Manajemen Katalog Menu Makanan & Minuman</h2>
                <%= alert%>
            </div>

            <!-- Form Tambah Data Menu -->
            <div style="background: white; padding: 20px; border-radius: 12px; margin-bottom: 25px; box-shadow: 0 4px 6px rgba(0,0,0,0.02);">
                <h3>Tambah Menu Kuliner</h3>
                <form action="menu.jsp" method="POST" style="display: grid; grid-template-columns: repeat(3, 1fr) auto; gap: 15px; margin-top: 15px; align-items: end;">
                    <div class="form-group">
                        <label>Nama Menu Hidangan</label>
                        <input type="text" name="nama_menu" class="form-control" placeholder="Contoh: Nasi Goreng Special" required>
                    </div>
                    <div class="form-group">
                        <label>Harga Satuan (Rp)</label>
                        <input type="number" name="harga" min="0" class="form-control" placeholder="Contoh: 25000" required>
                    </div>
                    <div class="form-group">
                        <label>Kategori (Relasi Key)</label>
                        <select name="id_kategori" class="form-control">
                            <%
                                try {
                                    Connection conn = DatabaseConfig.getConnection();
                                    ResultSet rsKategori = conn.createStatement().executeQuery("SELECT * FROM kategori_menu");
                                    while (rsKategori.next()) {
                                        out.print("<option value='" + rsKategori.getInt("id_kategori") + "'>" + rsKategori.getString("nama_kategori") + "</option>");
                                    }
                                    conn.close();
                                } catch (Exception e) {
                                }
                            %>
                        </select>
                    </div>
                    <button type="submit" name="simpan" class="form-control" style="background:#ff6b6b; color:white; font-weight:bold; cursor:pointer;">Simpan</button>
                </form>
            </div>

            <!-- Tabel Output Data Katalog Menu -->
            <div style="background: white; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.04);">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                    <h3>Daftar Menu Aktif</h3>
                    <form action="menu.jsp" method="GET">
                        <input type="text" name="search" value="<%= keyword%>" placeholder="Cari nama menu..." class="form-control" style="width: 250px;">
                    </form>
                </div>

                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID Menu</th>
                            <th>Nama Menu</th>
                            <th>Kategori</th>
                            <th>Harga Jual</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Connection conn = DatabaseConfig.getConnection();
                                // Query Join Menu dan Kategori (Kompleksitas Multi-tabel)
                                String sql = "SELECT m.*, k.nama_kategori FROM menu m "
                                        + "LEFT JOIN kategori_menu k ON m.id_kategori = k.id_kategori "
                                        + "WHERE m.nama_menu LIKE ? ORDER BY m.id_menu DESC";
                                PreparedStatement ps = conn.prepareStatement(sql);
                                ps.setString(1, "%" + keyword + "%");
                                ResultSet rs = ps.executeQuery();

                                while (rs.next()) {
                        %>
                        <tr>
                            <td>#MNU-<%= rs.getInt("id_menu")%></td>
                            <td><strong><%= rs.getString("nama_menu")%></strong></td>
                            <td><span class="status-badge ready" style="background:#e8f5e9; color:#2e7d32;"><%= rs.getString("nama_kategori")%></span></td>
                            <td>Rp <%= String.format("%,.2f", rs.getDouble("harga"))%></td>
                            <td>
                                <a href="menu.jsp?hapus=<%= rs.getInt("id_menu")%>" onclick="return confirm('Hakin ingin menghapus menu ini?')" style="color:#d9534f; text-decoration:none; font-weight:600;">Hapus</a>
                            </td>
                        </tr>
                        <%
                                }
                                conn.close();
                            } catch (Exception e) {
                                out.print("<tr><td colspan='5'>Gagal memuat katalog menu: " + e.getMessage() + "</td></tr>");
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>