<%@page import="java.sql.*"%>
<%@page import="com.restoran.config.DatabaseConfig"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String msg = "";
    if (request.getParameter("register") != null) {
        String nama = request.getParameter("nama");
        String usernameInput = request.getParameter("username");
        String passwordInput = request.getParameter("password");
        String email = request.getParameter("email");
        String telepon = request.getParameter("telepon");

        if (nama.trim().isEmpty() || usernameInput.trim().isEmpty() || passwordInput.trim().isEmpty()) {
            msg = "<div class='alert error'>Nama, Username, dan Password wajib diisi!</div>";
        } else {
            try {
                Connection conn = DatabaseConfig.getConnection();

                // 1. Cek apakah username sudah terpakai di tabel 'users'
                PreparedStatement psCheck = conn.prepareStatement("SELECT username FROM users WHERE username = ?");
                psCheck.setString(1, usernameInput.trim());
                ResultSet rsCheck = psCheck.executeQuery();

                if (rsCheck.next()) {
                    msg = "<div class='alert error'>Username sudah terdaftar! Gunakan username lain.</div>";
                    conn.close();
                } else {
                    conn.setAutoCommit(false); // Mengaktifkan blok Transaksi ACID

                    // 2. Simpan profil ke tabel pelanggan
                    String sqlPelanggan = "INSERT INTO pelanggan (nama, email, telepon) VALUES (?, ?, ?)";
                    PreparedStatement psPel = conn.prepareStatement(sqlPelanggan);
                    psPel.setString(1, nama.trim());
                    psPel.setString(2, email.isEmpty() ? "-" : email.trim());
                    psPel.setString(3, telepon.isEmpty() ? "-" : telepon.trim());
                    psPel.executeUpdate();

                    // 3. Simpan akun ke tabel 'users' dan kolom 'nama_lengkap' (Sudah disesuaikan)
                    String sqlUser = "INSERT INTO users (username, password, nama_lengkap, role) VALUES (?, ?, ?, 'Pelanggan')";
                    PreparedStatement psUser = conn.prepareStatement(sqlUser);
                    psUser.setString(1, usernameInput.trim());
                    psUser.setString(2, passwordInput.trim());
                    psUser.setString(3, nama.trim());
                    psUser.executeUpdate();

                    conn.commit(); // Eksekusi sukses bersamaan
                    msg = "<div class='alert success'>Pendaftaran Berhasil! Silakan <a href='login.jsp'>Login di sini</a>.</div>";
                    conn.close();
                }
            } catch (Exception e) {
                msg = "<div class='alert error'>Pendaftaran Gagal: " + e.getMessage() + "</div>";
            }
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Daftar Akun Baru - Sistem Reservasi</title>
        <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/style.css">
        <style>
            body {
                background: #f8f9fa;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                font-family: 'Segoe UI', sans-serif;
                margin: 0;
            }
            .register-container {
                background: white;
                padding: 40px;
                border-radius: 12px;
                box-shadow: 0 8px 24px rgba(0,0,0,0.08);
                width: 100%;
                max-width: 400px;
                box-sizing: border-box;
            }
            .register-container h2 {
                text-align: center;
                margin-bottom: 24px;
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
            .btn-submit {
                width: 100%;
                padding: 12px;
                background: #ff6b6b;
                color: white;
                border: none;
                border-radius: 6px;
                font-weight: bold;
                cursor:pointer;
                font-size: 16px;
                margin-top: 10px;
                transition: 0.2s;
            }
            .btn-submit:hover {
                background: #ee5253;
            }
            .alert {
                padding: 12px;
                border-radius: 6px;
                font-size: 14px;
                margin-bottom: 15px;
                text-align: center;
            }
            .alert.error {
                background: #fff5f5;
                color: #c92a2a;
                border: 1px solid #ffe3e3;
            }
            .alert.success {
                background: #ebfbee;
                color: #2b8a3e;
                border: 1px solid #d3f9d8;
            }
            .login-link {
                text-align: center;
                margin-top: 20px;
                font-size: 14px;
                color: #666;
            }
            .login-link a {
                color: #ff6b6b;
                text-decoration: none;
                font-weight: 500;
            }
            .login-link a:hover {
                text-decoration: underline;
            }
        </style>
    </head>
    <body>

        <div class="register-container">
            <h2>Daftar Akun</h2>

            <%= msg%>

            <form action="register.jsp" method="POST">
                <div class="form-group">
                    <label>Nama Lengkap</label>
                    <input type="text" name="nama" class="form-control" placeholder="Masukkan nama lengkap Anda" required>
                </div>
                <div class="form-group">
                    <label>Username (Untuk Login)</label>
                    <input type="text" name="username" class="form-control" placeholder="Buat username baru" required>
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" class="form-control" placeholder="Buat password keamanan" required>
                </div>
                <div class="form-group">
                    <label>Email (Opsional)</label>
                    <input type="email" name="email" class="form-control" placeholder="nama@email.com">
                </div>
                <div class="form-group">
                    <label>No. Telepon (Opsional)</label>
                    <input type="text" name="telepon" class="form-control" placeholder="Contoh: 08123456789">
                </div>

                <button type="submit" name="register" class="btn-submit">Daftar Sekarang</button>
            </form>

            <div class="login-link">
                Sudah punya akun? <a href="login.jsp">Login Sekarang</a>
            </div>
        </div>

    </body>
</html>