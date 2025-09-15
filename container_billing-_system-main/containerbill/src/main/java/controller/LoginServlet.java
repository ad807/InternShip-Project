package controller;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Seller;
import imp.SellerImpl;

import java.io.IOException;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        
        Seller sellerInput = new Seller();
        sellerInput.setEmail(email);
        sellerInput.setPassword(password);
        
        Seller loggedInSeller = sellerInput.loginSeller();
        
        if (loggedInSeller != null) {
            HttpSession session = request.getSession();
            session.setAttribute("sellerId", loggedInSeller.getId());
            session.setAttribute("sellerName", loggedInSeller.getName());
            session.setAttribute("sellerEmail", loggedInSeller.getEmail());
            session.setAttribute("sellerPassword", loggedInSeller.getPassword()); 

            response.sendRedirect("containerinput.jsp");
        } else {
            request.setAttribute("errorMsg", "Invalid email or password");
            RequestDispatcher rd = request.getRequestDispatcher("login.jsp");
            rd.forward(request, response);
        }
    }
}
