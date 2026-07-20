<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Login - Sistem Informasi Reservasi Restoran</title>
        <link rel="stylesheet" type="text/css" href="css/style.css">
        <style>
            body {
                display: flex;
                justify-content: center;
                align-items: center;
                background: linear-gradient(135deg, #ff6b6b, #ff8e53);
                font-family: 'Segoe UI', sans-serif;
                margin: 0;
                height: 100vh;
            }
            .login-container {
                background: white;
                padding: 40px;
                border-radius: 12px;
                box-shadow: 0 10px 25px rgba(0,0,0,0.15);
                width: 100%;
                max-width: 400px;
                box-sizing: border-box;
            }
            .login-container h2 {
                text-align: center;
                margin-bottom: 25px;
                color: #ff6b6b;
            }
            .form-group {
                margin-bottom: 16px;
            }
            .form-group label {
                display: block;
                margin-bottom: 6px;
                color: #495057;
                font-size: 14px;
                font-weight: 500;
            }
            .form-control {
                width: 100%;
                padding: 10px;
                border: 1px solid #ced4da;
                border-radius: 6px;
                box-sizing: border-box;
                font-size: 14px;
            }
            .btn-login {
                width: 100%;
                padding: 12px;
                background: #ff6b6b;
                color: white;
                border: none;
                border-radius: 6px;
                font-size: 16px;
                font-weight: 600;
                cursor: pointer;
                margin-top: 10px;
                transition: 0.2s;
            }
            .btn-login:hover {
                background: #ee5253;
            }
            .error-msg {
                color: #d9534f;
                margin-bottom: 15px;
                font-size: 14px;
                text-align: center;
                background: #fdf2f2;
                padding: 10px;
                border-radius: 6px;
                border: 1px solid #fde8e8;
            }
            .register-link {
                text-align: center;
                margin-top: 20px;
                font-size: 14px;
                color: #666;
            }
            .register-link a {
                color: #ff6b6b;
                text-decoration: none;
                font-weight: 600;
            }
            .register-link a:hover {
                text-decoration: underline;
            }
        </style>
    </head>
    <body>

        <div class="login-container">
            <h2>Sistem Reservasi</h2>

            <%
                String error = "";
                if (request.getMethod().equalsIgnoreCase("POST")) {
                    String userForm = request.getParameter("username");
                    String passForm = request.getParameter("password");

                    // Validasi input form kosong
                    if (userForm == null || userForm.trim().isEmpty() || passForm == null || passForm.trim().isEmpty()) {
                        error = "Username dan Password wajib diisi!";
                    } else {
                        try {
                            Connection conn = DatabaseConfig.getConnection();
                            // Menggunakan struktur tabel 'users' sesuai bawaan kode dasar Anda
                            String sql = "SELECT * FROM users WHERE username = ? AND password = ?";
                            PreparedStatement pstmt = conn.prepareStatement(sql);
                            pstmt.setString(1, userForm.trim());
                            pstmt.setString(2, passForm.trim());
                            ResultSet rs = pstmt.executeQuery();

                            if (rs.next()) {
                                // Menyimpan data kredensial ke Session scope
                                session.setAttribute("username", rs.getString("username"));
                                session.setAttribute("role", rs.getString("role"));
                                session.setAttribute("nama", rs.getString("nama_lengkap"));
                                session.setAttribute("id_user", rs.getInt("id_user"));

                                response.sendRedirect("index.jsp");
                                conn.close();
                                return;
                            } else {
                                error = "Username atau Password salah.";
                            }
                            conn.close();
                        } catch (Exception e) {
                            error = "Terjadi kesalahan sistem: " + e.getMessage();
                        }
                    }
                }
            %>

            <% if (!error.isEmpty()) {%>
            <div class="error-msg"><%= error%></div>
            <% }%>

            <form action="login.jsp" method="POST">
                <div class="form-group">
                    <label>Username</label>
                    <input type="text" name="username" class="form-control" required placeholder="Masukkan username">
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" class="form-control" required placeholder="Masukkan password">
                </div>
                <button type="submit" class="btn-login">Masuk Aplikasi</button>
            </form>

            <!-- Link navigasi tambahan untuk mendaftarkan akun baru -->
            <div class="register-link">
                Belum punya akun? <a href="register.jsp">Daftar Baru</a>
            </div>
        </div>

    </body>
</html>