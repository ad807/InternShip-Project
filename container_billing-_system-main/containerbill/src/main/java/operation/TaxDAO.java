package operation;

import java.util.List;
import model.Tax;

public interface TaxDAO {
    boolean insertTax(Tax tax);
    List<Tax> getTaxesBySeller(int sellerId);
    boolean updateGst(int taxId, float gstPercent);
    boolean updateServiceTax(int taxId, float serviceTax);
    boolean deleteTax(int taxId);
	double getBaseAmount(int sellerId);
}
