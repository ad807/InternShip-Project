package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Product;

import java.io.IOException;
import java.util.List;

@WebServlet("/ProductServlet")
public class ProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

   
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        int sellerId = (int) session.getAttribute("sellerId");

        if (action == null) {
            response.sendRedirect("productInput.jsp");
            return;
        }

        switch (action) {
            case "add": {
                float length = Float.parseFloat(request.getParameter("length"));
                float width = Float.parseFloat(request.getParameter("width"));
                float height = Float.parseFloat(request.getParameter("height"));
                float unitPrice = Float.parseFloat(request.getParameter("unit_price"));

                Product product = new Product(0, sellerId, length, width, height, unitPrice);
                product.insertProduct();
                break;
            }

            case "update": {
                int productId = Integer.parseInt(request.getParameter("productId"));
                float length = Float.parseFloat(request.getParameter("length"));
                float width = Float.parseFloat(request.getParameter("width"));
                float height = Float.parseFloat(request.getParameter("height"));
                float unitPrice = Float.parseFloat(request.getParameter("unit_price"));

                Product product = new Product();
                product.setProductId(productId);
                product.setLength(length);
                product.setWidth(width);
                product.setHeight(height);
                product.setUnitPrice(unitPrice);

                product.updateLength();
                product.updateWidth();
                product.updateHeight();
                product.updatePrice();
                break;
            }

            case "delete": {
                int productId = Integer.parseInt(request.getParameter("productId"));
                Product product = new Product();
                product.setProductId(productId);
                product.deleteProduct();
                break;
            }
        }

        response.sendRedirect("ProductServlet"); // Refresh
    }

  
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false); // don't create a new session if it doesn't exist

        if (session == null || session.getAttribute("sellerId") == null) {
           
            response.sendRedirect("login.jsp");
            return;
        }

        int sellerId;
        try {
            sellerId = (int) session.getAttribute("sellerId");
        } catch (Exception e) {
          
            response.sendRedirect("login.jsp");
            return;
        }

        System.out.println("sellerId = " + sellerId);

        List<Product> products = Product.getProductsBySeller(sellerId);
        double latestContainerVolume = new imp.ContainerImpl().getLatestContainerVolume(sellerId);


        request.setAttribute("products", products);
        request.setAttribute("latestContainerVolume", latestContainerVolume);

        request.getRequestDispatcher("productInput.jsp").forward(request, response);
    }
}

