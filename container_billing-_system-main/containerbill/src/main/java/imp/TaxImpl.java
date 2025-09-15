package imp;

import db.dbconnection;
import model.Tax;
import operation.TaxDAO;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TaxImpl implements TaxDAO {

    @Override
    public boolean insertTax(Tax tax) {
        try (Connection con = dbconnection.getConnection();
             CallableStatement cs = con.prepareCall("{CALL insert_tax_details(?, ?, ?)}")) {

            cs.setInt(1, tax.getSellerId());
            cs.setFloat(2, tax.getGstPercent());
            cs.setFloat(3, tax.getServiceTax());

            boolean hadResults = cs.execute();

            // Process the first result set (gst_amount)
            if (hadResults) {
                try (ResultSet rs = cs.getResultSet()) {
                    if (rs.next()) {
                        tax.setGstAmount(rs.getFloat("gst_amount"));
                    }
                }
            }

            // Move to next result set (service_tax_amount)
            if (cs.getMoreResults()) {
                try (ResultSet rs2 = cs.getResultSet()) {
                    if (rs2.next()) {
                        tax.setServiceTaxAmount(rs2.getFloat("service_tax_amount"));
                    }
                }
            }

            return true;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public List<Tax> getTaxesBySeller(int sellerId) {
        List<Tax> list = new ArrayList<>();

        try (Connection con = dbconnection.getConnection();
             CallableStatement cs = con.prepareCall("{CALL get_tax_by_seller(?)}")) {

            cs.setInt(1, sellerId);
            ResultSet rs = cs.executeQuery();

            while (rs.next()) {
                Tax t = new Tax();
                t.setTaxId(rs.getInt("tax_id"));
                t.setSellerId(sellerId);
                t.setGstPercent(rs.getFloat("gst_percent"));
                t.setServiceTax(rs.getFloat("service_tax"));
                list.add(t);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    @Override
    public boolean updateGst(int taxId, float gstPercent) {
        try (Connection con = dbconnection.getConnection();
             CallableStatement cs = con.prepareCall("{CALL update_gst_percent(?, ?)}")) {

            cs.setInt(1, taxId);
            cs.setFloat(2, gstPercent);
            cs.execute();
            return true;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    @Override
    public boolean updateServiceTax(int taxId, float serviceTax) {
        try (Connection con = dbconnection.getConnection();
             CallableStatement cs = con.prepareCall("{CALL update_service_tax(?, ?)}")) {

            cs.setInt(1, taxId);
            cs.setFloat(2, serviceTax);
            cs.execute();
            return true;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    @Override
    public boolean deleteTax(int taxId) {
        try (Connection con = dbconnection.getConnection();
             CallableStatement cs = con.prepareCall("{CALL delete_tax(?)}")) {

            cs.setInt(1, taxId);
            cs.execute();
            return true;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public double getBaseAmount(int sellerId) {
        double baseAmount = 0;

        try (Connection con = dbconnection.getConnection();
             CallableStatement cs = con.prepareCall("{CALL get_base_amount(?)}")) {

            cs.setInt(1, sellerId);

            boolean hasResults = cs.execute();
            if (hasResults) {
                try (ResultSet rs = cs.getResultSet()) {
                    if (rs.next()) {
                        baseAmount = rs.getDouble("base_amount");
                        System.out.println("Base Amount from DB: " + baseAmount);
                    }
                }
            }


        } catch (Exception e) {
            e.printStackTrace();
        }

        return baseAmount;
    }




}
