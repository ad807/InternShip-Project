package controller;

import model.Container;
import model.Seller;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/ContainerServlet")
public class ContainerServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer sellerId = (Integer) session.getAttribute("sellerId");

        if (sellerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            response.sendRedirect("containerinput.jsp");
            return;
        }

        switch (action) {
            case "add": {
                Container container = new Container();
                container.setLength(Double.parseDouble(request.getParameter("length")));
                container.setWidth(Double.parseDouble(request.getParameter("width")));
                container.setHeight(Double.parseDouble(request.getParameter("height")));
                container.insert(sellerId);
                break;
            }

            case "update": {
                Container container = new Container();
                container.setContainerId(Integer.parseInt(request.getParameter("containerId")));
                container.setLength(Double.parseDouble(request.getParameter("length")));
                container.setWidth(Double.parseDouble(request.getParameter("width")));
                container.setHeight(Double.parseDouble(request.getParameter("height")));
                container.updateAllDimensions();
                break;
            }

            case "delete": {
                Container container = new Container();
                container.setContainerId(Integer.parseInt(request.getParameter("containerId")));
                container.delete();
                break;
            }

            case "redirectUpdateSeller": {
                session.setAttribute("updateMode", true);
                response.sendRedirect("register.jsp");
                return;
            }

            case "updateSeller": {
                Seller seller = new Seller();
                seller.setId(sellerId);
                seller.setName(request.getParameter("name"));
                seller.setEmail(request.getParameter("email"));
                seller.setPassword(request.getParameter("password"));

                boolean nameUpdated = seller.updateName();
                boolean emailUpdated = seller.updateEmail();
                boolean passwordUpdated = seller.updatePassword();

                if (nameUpdated && emailUpdated && passwordUpdated) {
                    session.setAttribute("sellerName", seller.getName());
                    session.setAttribute("sellerEmail", seller.getEmail());
                    session.setAttribute("sellerPassword", seller.getPassword());
                    response.sendRedirect("containerinput.jsp");
                } else {
                    request.setAttribute("errorMsg", "Update failed.");
                    request.getRequestDispatcher("register.jsp").forward(request, response);
                }
                return;
            }

            case "deleteSeller": {
                Seller seller = new Seller();
                seller.setId(sellerId);
                boolean deleted = seller.delete();
                if (deleted) {
                    session.invalidate();
                    response.sendRedirect("login.jsp");
                } else {
                    request.setAttribute("errorMsg", "Deletion failed. Please try again.");
                    request.getRequestDispatcher("containerinput.jsp").forward(request, response);
                }
                return;
            }
        }

        
        response.sendRedirect("ContainerServlet");
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer sellerId = (Integer) session.getAttribute("sellerId");

        if (sellerId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Container container = new Container();
        List<Container> containers = container.getContainersBySeller(sellerId);

        request.setAttribute("containers", containers);
        RequestDispatcher rd = request.getRequestDispatcher("containerinput.jsp");
        rd.forward(request, response);
    }
}
