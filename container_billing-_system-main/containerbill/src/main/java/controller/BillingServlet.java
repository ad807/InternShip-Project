package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import model.Bill;
import operation.BillingDAO;
import imp.BillingDAOImpl;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/BillingServlet")
public class BillingServlet extends HttpServlet {

    private final BillingDAO billingDAO = new BillingDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer sellerId = (Integer) session.getAttribute("sellerId");

        if (sellerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing action parameter");
            return;
        }

        try {
            switch (action) {
                case "generate":
                    billingDAO.generateBill(sellerId); 
                    break;

                case "delete":
                    String billIdStr = request.getParameter("billId");
                    if (billIdStr == null || billIdStr.isEmpty()) {
                        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing billId parameter");
                        return;
                    }

                    int billId = Integer.parseInt(billIdStr);
                    billingDAO.deleteBill(billId); // Calls stored procedure to delete bill
                    break;

                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown action: " + action);
                    return;
            }

            // After action, load updated bill list
            List<Bill> bills = billingDAO.getBillsBySeller(sellerId);
            request.setAttribute("bills", bills);
            request.getRequestDispatcher("billingSummary.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error processing action: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer sellerId = (Integer) session.getAttribute("sellerId");

        if (sellerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String billIdStr = request.getParameter("billId");
        List<Bill> bills = new ArrayList<>();

        if (billIdStr != null && !billIdStr.isEmpty()) {
            try {
                int billId = Integer.parseInt(billIdStr);
                // get all bills for the seller
                List<Bill> allBills = billingDAO.getBillsBySeller(sellerId);

                // filter for the billId
                for (Bill b : allBills) {
                    if (b.getBillId() == billId) {
                        bills.add(b);
                        break;
                    }
                }

            } catch (NumberFormatException e) {
                e.printStackTrace();
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid bill ID format");
                return;
            }
        } else {
            // No billId → show all bills
            bills = billingDAO.getBillsBySeller(sellerId);
        }

        request.setAttribute("bills", bills);
        request.getRequestDispatcher("billingSummary.jsp").forward(request, response);
    }
}
