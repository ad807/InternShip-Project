package model;

import imp.TaxImpl;
import java.util.List;

public class Tax {
    private int taxId;
    private int sellerId;
    private float gstPercent;
    private float serviceTax;
    private float gstAmount;
    private float serviceTaxAmount;

    public Tax() {}

    public Tax(int taxId, int sellerId, float gstPercent, float serviceTax) {
        this.taxId = taxId;
        this.sellerId = sellerId;
        this.gstPercent = gstPercent;
        this.serviceTax = serviceTax;
    }

    // Getters and Setters
    public int getTaxId() { return taxId; }
    public void setTaxId(int taxId) { this.taxId = taxId; }

    public int getSellerId() { return sellerId; }
    public void setSellerId(int sellerId) { this.sellerId = sellerId; }

    public float getGstPercent() { return gstPercent; }
    public void setGstPercent(float gstPercent) { this.gstPercent = gstPercent; }

    public float getServiceTax() { return serviceTax; }
    public void setServiceTax(float serviceTax) { this.serviceTax = serviceTax; }

    public float getGstAmount() { return gstAmount; }
    public void setGstAmount(float gstAmount) { this.gstAmount = gstAmount; }

    public float getServiceTaxAmount() { return serviceTaxAmount; }
    public void setServiceTaxAmount(float serviceTaxAmount) { this.serviceTaxAmount = serviceTaxAmount; }

    // Operations
    public boolean insertTax() {
        return new TaxImpl().insertTax(this);
    }

    public boolean updateGst() {
        return new TaxImpl().updateGst(this.taxId, this.gstPercent);
    }

    public boolean updateServiceTax() {
        return new TaxImpl().updateServiceTax(this.taxId, this.serviceTax);
    }

    public boolean deleteTax() {
        return new TaxImpl().deleteTax(this.taxId);
    }

    public static List<Tax> getTaxesBySeller(int sellerId) {
        return new TaxImpl().getTaxesBySeller(sellerId);
    }
//    public static Tax getLatestCalculatedAmounts(int sellerId) {
//        return new TaxImpl().getLatestCalculatedTaxAmounts(sellerId);
//    }

}
