package model;

import imp.SellerImpl;

public class Seller {
    private int id;
    private String name;
    private String email;
    private String password;

 
    public Seller() {}

    public Seller(int id, String name, String email, String password) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.password = password;
    }

   
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

  

    public boolean registerSeller() {
        return new SellerImpl().registerSeller(this);
    }

    public Seller loginSeller() {
        return new SellerImpl().loginSeller(this.email, this.password);
    }

    public boolean updateName() {
        return new SellerImpl().updateSellerName(this.id, this.name);
    }

    public boolean updateEmail() {
        return new SellerImpl().updateSellerEmail(this.id, this.email);
    }

    public boolean updatePassword() {
        return new SellerImpl().updateSellerPassword(this.id, this.password);
    }

    public boolean delete() {
        return new SellerImpl().deleteSeller(this.id);
    }
}
