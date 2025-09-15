package controller;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Tax;

import java.io.IOException;
import java.util.List;

import imp.TaxImpl;

@WebServlet("/TaxServlet")
public class TaxServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        int sellerId = (int) session.getAttribute("sellerId");

        if (action == null) {
            response.sendRedirect("taxInput.jsp");
            return;
        }

        switch (action) {
            case "add":
                float gst = Float.parseFloat(request.getParameter("gst_percent"));
                float serviceTax = Float.parseFloat(request.getParameter("service_tax"));

                Tax tax = new Tax(0, sellerId, gst, serviceTax);
                tax.insertTax(); // Calls insert operation via POJO
                break;

            case "update":
                int taxId = Integer.parseInt(request.getParameter("tax_id"));

                if (request.getParameter("gst_percent") != null) {
                    float newGst = Float.parseFloat(request.getParameter("gst_percent"));
                    Tax t = new Tax();
                    t.setTaxId(taxId);
                    t.setGstPercent(newGst);
                    t.updateGst();
                }

                if (request.getParameter("service_tax") != null) {
                    float newService = Float.parseFloat(request.getParameter("service_tax"));
                    Tax t = new Tax();
                    t.setTaxId(taxId);
                    t.setServiceTax(newService);
                    t.updateServiceTax();
                }
                break;

            case "delete":
                int deleteId = Integer.parseInt(request.getParameter("tax_id"));
                Tax deleteTax = new Tax();
                deleteTax.setTaxId(deleteId);
                deleteTax.deleteTax();
                break;
        }

        response.sendRedirect("TaxServlet");

    }
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("sellerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int sellerId = (int) session.getAttribute("sellerId");

        // Fetch tax data for this seller
        List<Tax> taxes = Tax.getTaxesBySeller(sellerId);
        request.setAttribute("taxes", taxes);

        // Get base amount
        double baseAmount = new TaxImpl().getBaseAmount(sellerId);
        request.setAttribute("baseAmount", baseAmount);
        

        RequestDispatcher rd = request.getRequestDispatcher("taxInput.jsp");
        rd.forward(request, response);
    }

}
