<%@ page session="true" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Tax" %>
<%
  Integer sellerId = (Integer) session.getAttribute("sellerId");
  String sellerName = (String) session.getAttribute("sellerName");
  String sellerEmail = (String) session.getAttribute("sellerEmail");
  List<Tax> taxes = (List<Tax>) request.getAttribute("taxes");

  Double baseAmountAttr = (Double) request.getAttribute("baseAmount");
  double baseAmount = (baseAmountAttr != null) ? baseAmountAttr : 0.0;

  String mode = request.getParameter("mode");
  String gstPercent = request.getParameter("gst_percent");
  String serviceTax = request.getParameter("service_tax");
  String taxId = request.getParameter("tax_id");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Tax Input - Container Billing System</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    body { background-color: #f5faff; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
    .dashboard-wrapper { display: flex; min-height: 100vh; }
    .sidebar {
      width: 250px; background-color: #e8f0fe; padding: 30px 20px; color: #1d4ed8;
      display: flex; flex-direction: column; justify-content: space-between;
    }
    .sidebar h4 { font-weight: bold; margin-bottom: 30px; text-align: center; }
    .sidebar .nav-link {
      border-radius: 8px; font-weight: 600; margin-bottom: 10px; padding: 12px;
      text-align: center; transition: all 0.2s ease; color: #1d4ed8; background-color: white;
    }
    .sidebar .nav-link:hover { background-color: #2563eb; color: white; }
    .sidebar .nav-link.active { background-color: #1d4ed8; color: white !important; }
    .account-label img { width: 40px; }
    .main-content {
      flex: 1; padding: 40px; background-color: #ffffff; border-top-left-radius: 20px;
      border-bottom-left-radius: 20px; box-shadow: -2px 0 10px rgba(0,0,0,0.05);
    }
    .form-title { font-weight: bold; font-size: 24px; margin-bottom: 25px; color: #2c3e50; }
    .card-style {
      background-color: #f0f6ff; border-radius: 15px; padding: 30px;
      box-shadow: 0 10px 25px rgba(0, 0, 0, 0.05);
    }
    .btn-custom { background-color: #1d4ed8; border: none; color: white; }
    .btn-custom:hover { background-color: #2563eb; }
    .table thead { background-color: #1d4ed8; color: white; }
  </style>
</head>
<body>
<div class="dashboard-wrapper">
  <div class="sidebar">
    <div>
      <h4>Tax Dashboard</h4>
      <nav class="nav flex-column">
        <a class="nav-link" href="containerinput.jsp">Container Input</a>
        <a class="nav-link" href="productInput.jsp">Product Input</a>
        <a class="nav-link" href="shippingInput.jsp">Shipping Input</a>
        <a class="nav-link active" href="#">Tax Input</a>
        <a class="nav-link" href="billingSummary.jsp">Billing Summary</a>
      </nav>
    </div>
    <div class="text-center">
      <label class="account-label">
        <img src="https://cdn-icons-png.flaticon.com/512/1144/1144760.png" alt="Account Icon"><br>
        <span>My Account</span>
      </label>
      <div class="account-info-box">
        <p><strong>Seller ID:</strong> <%= sellerId %></p>
        <p><strong>Name:</strong> <%= sellerName %></p>
        <p><strong>Email:</strong> <%= sellerEmail %></p>
      </div>
    </div>
  </div>

  <div class="main-content">
    <div class="card-style mb-4">
      <div class="form-title">Add Tax Values</div>
      <form action="TaxServlet" method="post">
        <input type="hidden" name="action" value="<%= ("edit".equals(mode)) ? "update" : "add" %>">
        <% if ("edit".equals(mode)) { %>
          <input type="hidden" name="tax_id" value="<%= taxId %>">
        <% } %>
        <div class="row mb-3">
          <div class="col-md-6">
            <label class="form-label">GST (%)</label>
            <input type="number" name="gst_percent" class="form-control" step="0.01" required value="<%= (gstPercent != null) ? gstPercent : "" %>">
          </div>
          <div class="col-md-6">
            <label class="form-label">Service Tax (%)</label>
            <input type="number" name="service_tax" class="form-control" step="0.01" required value="<%= (serviceTax != null) ? serviceTax : "" %>">
          </div>
        </div>
        <div class="text-end">
          <button type="submit" class="btn btn-custom px-4">
            <%= ("edit".equals(mode)) ? "Update Tax" : "Add Tax" %>
          </button>
        </div>
      </form>
    </div>

    <div class="card-style">
      <div class="form-title">Tax History</div>
     
      <div class="table-responsive">
        <table class="table table-bordered table-hover text-center">
          <thead>
            <tr>
              <th>Tax ID</th>
              <th>GST (%)</th>
              <th>Service Tax (%)</th>
              <th>GST Amount</th>
              <th>Service Tax Amount</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
          <% if (taxes != null && !taxes.isEmpty()) {
              for (Tax t : taxes) {
                  double gstAmt = baseAmount * t.getGstPercent() / 100.0;
                  double serviceAmt = baseAmount * t.getServiceTax() / 100.0;
          %>
            <tr>
              <td><%= t.getTaxId() %></td>
              <td><%= t.getGstPercent() %></td>
              <td><%= t.getServiceTax() %></td>
              <td><%= String.format("%.2f", gstAmt) %></td>
              <td><%= String.format("%.2f", serviceAmt) %></td>
              <td>
                <form action="TaxServlet" method="get" style="display:inline;">
                  <input type="hidden" name="mode" value="edit">
                  <input type="hidden" name="tax_id" value="<%= t.getTaxId() %>">
                  <input type="hidden" name="gst_percent" value="<%= t.getGstPercent() %>">
                  <input type="hidden" name="service_tax" value="<%= t.getServiceTax() %>">
                  <button type="submit" class="btn btn-sm btn-warning">Update</button>
                </form>
                <form action="TaxServlet" method="post" style="display:inline;">
                  <input type="hidden" name="action" value="delete">
                  <input type="hidden" name="tax_id" value="<%= t.getTaxId() %>">
                  <button type="submit" class="btn btn-sm btn-danger">Delete</button>
                </form>
              </td>
            </tr>
          <% } } else { %>
            <tr><td colspan="6">No tax records available.</td></tr>
          <% } %>
          </tbody>
        </table>
      </div>
        <div class="d-flex justify-content-between mt-4">
                <form action="TaxServlet" method="get">
          <input type="hidden" name="page" value="next">
          <button type="submit" class="btn btn-outline-primary">show</button>
        </form>
      </div>
    </div>
  </div>
</div>
</body>
</html>
