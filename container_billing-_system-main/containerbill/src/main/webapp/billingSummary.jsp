<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Bill" %>

<%
    Integer sellerId = (Integer) session.getAttribute("sellerId");
    String sellerName = (String) session.getAttribute("sellerName");
    String sellerEmail = (String) session.getAttribute("sellerEmail");
    List<Bill> billList = (List<Bill>) request.getAttribute("bills"); %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Invoice - Container Billing System</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    body { background-color: #f5faff; font-family: 'Segoe UI', Tahoma, sans-serif; }
    .dashboard-wrapper { display: flex; min-height: 100vh; }
    .sidebar { width: 250px; background-color: #e8f0fe; padding: 30px 20px; color: #1d4ed8; display: flex; flex-direction: column; justify-content: space-between; }
    .sidebar .nav-link { border-radius: 8px; font-weight: 600; margin-bottom: 10px; padding: 12px; text-align: center; transition: 0.2s; color: #1d4ed8; background-color: white; }
    .sidebar .nav-link.active, .sidebar .nav-link:hover { background-color: #1d4ed8; color: white; }
    .main-content { flex: 1; padding: 40px; background-color: white; border-top-left-radius: 20px; border-bottom-left-radius: 20px; box-shadow: -2px 0 10px rgba(0,0,0,0.05); }
    .form-title { font-weight: bold; font-size: 24px; margin-bottom: 25px; color: #2c3e50; }
    .card-style { background-color: #f0f6ff; border-radius: 15px; padding: 30px; box-shadow: 0 10px 25px rgba(0, 0, 0, 0.05); }
    .table thead { background-color: #1d4ed8; color: white; }
    .invoice-box td { padding: 8px; }
  </style>
</head>
<body>
<div class="dashboard-wrapper">
  <div class="sidebar">
    <h4>Billing Dashboard</h4>
    <nav class="nav flex-column">
      <a class="nav-link" href="containerinput.jsp">Container Input</a>
      <a class="nav-link" href="productInput.jsp">Product Input</a>
      <a class="nav-link" href="shippingInput.jsp">Shipping Input</a>
      <a class="nav-link" href="taxInput.jsp">Tax Input</a>
      <a class="nav-link active" href="#">Billing Summary</a>
    </nav>
    <div class="account-info-box text-center mt-3 bg-white p-3 rounded">
      <p><strong>Seller ID:</strong> <%= sellerId %></p>
      <p><strong>Name:</strong> <%= sellerName %></p>
      <p><strong>Email:</strong> <%= sellerEmail %></p>
    </div>
  </div>

  <div class="main-content">
    <% if (billList != null && !billList.isEmpty()) {
         Bill latest = billList.get(billList.size() - 1);
    %>
    <div class="card-style mb-4">
      <div class="form-title">Latest Invoice Summary</div>
<table class="table table-bordered invoice-box">
  <tr><td><strong>Seller ID:</strong></td><td><%= sellerId %></td></tr>
  <tr><td><strong>Seller Name:</strong></td><td><%= sellerName %></td></tr>
  <tr><td><strong>Seller Email:</strong></td><td><%= sellerEmail %></td></tr>

  <tr><td><strong>Product Total:</strong></td><td>₹ <%= String.format("%.2f", latest.getTotalProduct()) %> </td></tr>
  <tr><td><strong>Shipping Charges:</strong></td><td>₹ <%= latest.getTotalShipping() %></td></tr>

  <tr><td><strong>GST:</strong></td><td>₹ <%= String.format("%.2f", latest.getGstAmount()) %> </td></tr>
  <tr><td><strong>Service Tax:</strong></td><td>₹ <%= String.format("%.2f", latest.getServiceTaxAmt()) %> </td></tr>

  <tr class="table-light"><td><strong>Grand Total:</strong></td><td><strong>₹ <%= String.format("%.2f", latest.getFinalTotal()) %></strong></td></tr>
  <tr><td><strong>Date:</strong></td><td><%= latest.getDateGenerated() %></td></tr>
</table>


    
    <% } else { %>
    <div class="alert alert-warning">No invoice data found.</div>
    <% } %>

    <!-- Generate New Bill -->
    <form method="post" action="BillingServlet" style="display:inline;">
  <input type="hidden" name="action" value="generate">
  <input type="hidden" name="sellerId" value="<%= session.getAttribute("sellerId") %>">
  <button class="btn btn-success btn-sm">Generate Bill</button>
</form>


    <!--  Billing History Table -->
    <div class="card-style">
      <div class="form-title">Billing History</div>
      <table class="table table-bordered text-center">
        <thead>
        <tr>
          <th>Bill ID</th>
          <th>Date</th>
          <th>Total</th>
          <th>Actions</th>
        </tr>
        </thead>
        <tbody>
        <% if (billList != null && !billList.isEmpty()) {
             for (Bill bill : billList) {
        %>
          <tr>
            <td><%= bill.getBillId() %></td>
           <td><%= bill.getDateGenerated() %></td>
<td>₹ <%= String.format("%.2f", bill.getFinalTotal()) %> </td>


            <td>
              <form method="get" action="BillingServlet" style="display:inline;">
  <input type="hidden" name="billId" value="<%= bill.getBillId() %>">
  <button class="btn btn-primary btn-sm">Show</button>
</form>
              <form method="post" action="BillingServlet" style="display:inline;">
  <input type="hidden" name="action" value="delete">
  <input type="hidden" name="billId" value="<%= bill.getBillId() %>">
  <button class="btn btn-danger btn-sm">Delete</button>
</form>

            </td>
          </tr>
        <% } } else { %>
          <tr><td colspan="4">No billing history found.</td></tr>
        <% } %>
        </tbody>
      </table>
    </div>
     <div class="d-flex justify-content-between mt-4">
                <form action="BillingServlet" method="get">
          <input type="hidden" name="page" value="next">
          <button type="submit" class="btn btn-outline-primary">View bill </button>
        </form>
      </div>

  </div>
</div>
</body>
</html>
