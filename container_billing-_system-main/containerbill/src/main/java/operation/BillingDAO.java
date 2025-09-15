package operation;

import model.Bill;
import java.util.List;

public interface BillingDAO {
    void generateBill(int sellerId);
    void deleteBill(int billId);
    List<Bill> getBillsBySeller(int sellerId);
}
