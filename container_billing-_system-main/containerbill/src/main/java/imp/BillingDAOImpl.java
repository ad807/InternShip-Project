package imp;

import model.Bill;
import operation.BillingDAO;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import db.dbconnection;

public class BillingDAOImpl implements BillingDAO {

    @Override
    public void generateBill(int sellerId) {
        try (Connection con = dbconnection.getConnection()) {
            CallableStatement cs = con.prepareCall("{CALL generate_billing_summary(?)}");
            cs.setInt(1, sellerId);
            cs.execute();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteBill(int billId) {
        try (Connection con = dbconnection.getConnection()) {
            CallableStatement cs = con.prepareCall("{CALL delete_billing_by_id(?)}");
            cs.setInt(1, billId);
            cs.execute();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Bill> getBillsBySeller(int sellerId) {
        List<Bill> bills = new ArrayList<>();

        try (Connection con = dbconnection.getConnection()) {
            CallableStatement cs = con.prepareCall("{CALL show_billing_summary(?)}");
            cs.setInt(1, sellerId);
            ResultSet rs = cs.executeQuery();

            while (rs.next()) {
                Bill bill = new Bill();
                bill.setBillId(rs.getInt("bill_id"));
                bill.setSellerId(rs.getInt("seller_id"));
                bill.setTotalProduct(rs.getFloat("total_product"));
                bill.setTotalShipping(rs.getFloat("total_shipping"));
                bill.setGstAmount(rs.getFloat("gst_amount"));
                bill.setServiceTaxAmt(rs.getFloat("service_tax_amt"));
                bill.setFinalTotal(rs.getFloat("final_total"));
                bill.setDateGenerated(rs.getTimestamp("date_generated"));

                bills.add(bill);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return bills;
    }
}
