<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String userIn = request.getParameter("username");
    String passIn = request.getParameter("password");

    try {
        Connection conn = DatabaseConfig.getConnection();
        // Query untuk memeriksa kecocokan username dan password
        String sql = "SELECT * FROM users WHERE username = ? AND password = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, userIn);
        ps.setString(2, passIn);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            // JIKA COCOK: Simpan informasi user ke dalam Session
            session.setAttribute("username", rs.getString("username"));
            session.setAttribute("role", rs.getString("role")); // Menyimpan 'admin' atau 'pelanggan'
            session.setAttribute("nama", rs.getString("nama"));

            // Alihkan ke halaman dashboard utama
            response.sendRedirect("index.jsp");
        } else {
            // JIKA SALAH: Kembalikan ke halaman login dengan status gagal
            response.sendRedirect("login.jsp?pesan=gagal");
        }

        rs.close();
        ps.close();
        conn.close();
    } catch (Exception e) {
        // Jika terjadi error koneksi database, tampilkan di browser
        out.print("Terjadi kesalahan sistem: " + e.getMessage());
    }
%>