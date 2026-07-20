<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Menghapus seluruh data session yang aktif
    session.invalidate();

    // Mengembalikan user ke halaman login luar
    response.sendRedirect("login.jsp");
%>