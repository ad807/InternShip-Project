package controller;

import model.ShippingCost;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/ShippingServlet")
public class ShippingServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer sellerId = (Integer) session.getAttribute("sellerId");

        String action = request.getParameter("action");
        if (action == null) {
            response.sendRedirect("shippingInput.jsp");
            return;
        }

        switch (action) {
            case "add": {
                ShippingCost s = new ShippingCost();
                s.setSellerId(sellerId);
                s.setOceanFreight(Float.parseFloat(request.getParameter("ocean_freight")));
                s.setRentPerDay(Float.parseFloat(request.getParameter("rent_per_day")));
                s.setNumDays(Integer.parseInt(request.getParameter("num_days")));
                s.setPortHandling(Float.parseFloat(request.getParameter("port_handling")));
                s.setInlandTransport(Float.parseFloat(request.getParameter("inland_transport")));
                s.setInsurance(Float.parseFloat(request.getParameter("insurance")));
                s.addShippingCost();
                break;
            }

            case "update": {
                ShippingCost s = new ShippingCost();
                s.setShippingId(Integer.parseInt(request.getParameter("shippingId")));
                s.setOceanFreight(Float.parseFloat(request.getParameter("ocean_freight")));
                s.setRentPerDay(Float.parseFloat(request.getParameter("rent_per_day")));
                s.setNumDays(Integer.parseInt(request.getParameter("num_days")));
                s.setPortHandling(Float.parseFloat(request.getParameter("port_handling")));
                s.setInlandTransport(Float.parseFloat(request.getParameter("inland_transport")));
                s.setInsurance(Float.parseFloat(request.getParameter("insurance")));
                s.updateAllCosts();
                break;
            }

            case "delete": {
                ShippingCost s = new ShippingCost();
                s.setShippingId(Integer.parseInt(request.getParameter("shippingId")));
                s.delete();
                break;
            }
        }

        response.sendRedirect("ShippingServlet");
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer sellerId = (Integer) session.getAttribute("sellerId");

        if (sellerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        List<ShippingCost> shippingCosts = ShippingCost.getAllBySeller(sellerId);

        request.setAttribute("shippingCosts", shippingCosts);
        RequestDispatcher rd = request.getRequestDispatcher("shippingInput.jsp");
        rd.forward(request, response);
    }
}
