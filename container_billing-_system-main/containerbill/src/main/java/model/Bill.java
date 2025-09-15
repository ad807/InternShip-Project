package model;

import java.sql.Timestamp;

public class Bill {
    private int billId;
    private int sellerId;
    private float totalProduct;
    private float totalShipping;
    private float gstAmount;
    private float serviceTaxAmt;
    private float finalTotal;
    private Timestamp dateGenerated;

    // Getters and Setters
    public int getBillId() {
        return billId;
    }

    public void setBillId(int billId) {
        this.billId = billId;
    }

    public int getSellerId() {
        return sellerId;
    }

    public void setSellerId(int sellerId) {
        this.sellerId = sellerId;
    }

    public float getTotalProduct() {
        return totalProduct;
    }

    public void setTotalProduct(float totalProduct) {
        this.totalProduct = totalProduct;
    }

    public float getTotalShipping() {
        return totalShipping;
    }

    public void setTotalShipping(float totalShipping) {
        this.totalShipping = totalShipping;
    }

    public float getGstAmount() {
        return gstAmount;
    }

    public void setGstAmount(float gstAmount) {
        this.gstAmount = gstAmount;
    }

    public float getServiceTaxAmt() {
        return serviceTaxAmt;
    }

    public void setServiceTaxAmt(float serviceTaxAmt) {
        this.serviceTaxAmt = serviceTaxAmt;
    }

    public float getFinalTotal() {
        return finalTotal;
    }

    public void setFinalTotal(float finalTotal) {
        this.finalTotal = finalTotal;
    }

    public Timestamp getDateGenerated() {
        return dateGenerated;
    }

    public void setDateGenerated(Timestamp dateGenerated) {
        this.dateGenerated = dateGenerated;
    }
}
