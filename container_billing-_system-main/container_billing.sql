create database container;

use container;


-- Seller Table
CREATE TABLE seller_ports (
    seller_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL  
);

-- Containers Table
CREATE TABLE containers (
    container_id INT PRIMARY KEY AUTO_INCREMENT,
    seller_id INT,
    length FLOAT NOT NULL,
    width FLOAT NOT NULL,
    height FLOAT NOT NULL,
    FOREIGN KEY (seller_id) REFERENCES seller_ports(seller_id) ON DELETE CASCADE
);

-- Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    seller_id INT,
    length FLOAT NOT NULL,
    width FLOAT NOT NULL,
    height FLOAT NOT NULL,
    unit_price FLOAT NOT NULL,
    FOREIGN KEY (seller_id) REFERENCES seller_ports(seller_id) ON DELETE CASCADE
);

-- Shipping Costs Table
CREATE TABLE shipping_costs (
    shipping_id INT PRIMARY KEY AUTO_INCREMENT,
    seller_id INT,
    ocean_freight FLOAT,
    rent_per_day FLOAT,
    num_days INT,
    port_handling FLOAT,
    inland_transport FLOAT,
    insurance FLOAT,
    FOREIGN KEY (seller_id) REFERENCES seller_ports(seller_id) ON DELETE CASCADE
);

-- Taxes Table
CREATE TABLE taxes (
    tax_id INT PRIMARY KEY AUTO_INCREMENT,
    seller_id INT,
    gst_percent FLOAT,
    service_tax FLOAT,
    FOREIGN KEY (seller_id) REFERENCES seller_ports(seller_id) ON DELETE CASCADE
);

-- Billing Table
CREATE TABLE billing (
    bill_id INT PRIMARY KEY AUTO_INCREMENT,
    seller_id INT,
    total_product FLOAT,
    total_shipping FLOAT,
    gst_amount FLOAT,
    service_tax_amt FLOAT,
    final_total FLOAT,
    date_generated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (seller_id) REFERENCES seller_ports(seller_id) ON DELETE CASCADE
);

-- register ///////////////////////////////////////////////////////////////////////////////////////////////--  

DELIMITER //

CREATE PROCEDURE register_seller(
    IN p_name VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_password VARCHAR(100)
)
BEGIN
    DECLARE existing_email INT;

    SELECT COUNT(*) INTO existing_email
    FROM seller_ports
    WHERE email = p_email;

    IF existing_email = 0 THEN
        -- Hash the password using SHA-256 and insert
        INSERT INTO seller_ports (name, email, password)
        VALUES (p_name, p_email, SHA2(p_password, 256));
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email already registered';
    END IF;
END //

DELIMITER ;



DELIMITER //

CREATE PROCEDURE update_seller_name(
    IN p_seller_id INT,
    IN p_name VARCHAR(100)
)
BEGIN
    UPDATE seller_ports
    SET name = p_name
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_seller_email(
    IN p_seller_id INT,
    IN p_email VARCHAR(100)
)
BEGIN
    UPDATE seller_ports
    SET email = p_email
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;


DELIMITER //

DELIMITER //


CREATE PROCEDURE update_seller_password(
    IN p_seller_id INT,
    IN p_password VARCHAR(100)
)
BEGIN
    UPDATE seller_ports
    SET password = SHA2(p_password, 256)
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;



DELIMITER //

CREATE PROCEDURE delete_seller(
    IN p_seller_id INT
)
BEGIN
    DELETE FROM seller_ports
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE get_seller_by_id(
    IN p_seller_id INT
)
BEGIN
    SELECT seller_id, name, email
    FROM seller_ports
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;





-- login////////////////////////////////////////////////////////////////////////////////////////////////////////////

DELIMITER &&

CREATE PROCEDURE login_check_email(
    IN input_email VARCHAR(100),
    IN input_password VARCHAR(100)
)
BEGIN
    DECLARE user_count INT;

 
    SELECT COUNT(*) INTO user_count
    FROM seller_ports
    WHERE email = input_email
      AND password = SHA2(input_password, 256);


    IF user_count > 0 THEN
        SELECT seller_id, name, email, 'LOGIN SUCCESSFULLY' AS message
        FROM seller_ports
        WHERE email = input_email
          AND password = SHA2(input_password, 256);
    ELSE
        SELECT 'INVALID EMAIL OR PASSWORD' AS message;
    END IF;
END &&

DELIMITER ;


 -- container ///////////////////////////////////////////////////////////////////////////////////////////////////////////
 
 DELIMITER //

CREATE PROCEDURE insert_container(
    IN p_seller_id INT,
    IN p_length FLOAT,
    IN p_width FLOAT,
    IN p_height FLOAT
)
BEGIN
    DECLARE v_volume FLOAT;

    -- Calculate volume
    SET v_volume = p_length * p_width * p_height;

    -- Insert container
    INSERT INTO containers (seller_id, length, width, height)
    VALUES (p_seller_id, p_length, p_width, p_height);

    -- Return volume
    SELECT v_volume AS volume_m3;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE get_containers_by_seller(
    IN p_seller_id INT
)
BEGIN
    SELECT container_id, length, width, height,
           (length * width * height) AS volume_m3
    FROM containers
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;




DELIMITER //

CREATE PROCEDURE update_container_length(
    IN p_container_id INT,
    IN p_length FLOAT
)
BEGIN
    DECLARE c_width FLOAT;
    DECLARE c_height FLOAT;
    DECLARE volume FLOAT;

    -- Get width and height
    SELECT width, height INTO c_width, c_height
    FROM containers WHERE container_id = p_container_id;

    -- Update length
    UPDATE containers SET length = p_length WHERE container_id = p_container_id;

    -- Recalculate volume
    SET volume = p_length * c_width * c_height;

    -- Return volume
    SELECT volume AS container_volume;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE update_container_width(
    IN p_container_id INT,
    IN p_width FLOAT
)
BEGIN
    DECLARE c_length FLOAT;
    DECLARE c_height FLOAT;
    DECLARE volume FLOAT;

    SELECT length, height INTO c_length, c_height
    FROM containers WHERE container_id = p_container_id;

    UPDATE containers SET width = p_width WHERE container_id = p_container_id;

    SET volume = c_length * p_width * c_height;

    SELECT volume AS container_volume;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_container_height(
    IN p_container_id INT,
    IN p_height FLOAT
)
BEGIN
    DECLARE c_length FLOAT;
    DECLARE c_width FLOAT;
    DECLARE volume FLOAT;

    SELECT length, width INTO c_length, c_width
    FROM containers WHERE container_id = p_container_id;

    UPDATE containers SET height = p_height WHERE container_id = p_container_id;

    SET volume = c_length * c_width * p_height;

    SELECT volume AS container_volume;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE delete_container(
    IN p_container_id INT
)
BEGIN
    DELETE FROM containers
    WHERE container_id = p_container_id;
END //

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE get_latest_container_volume(IN in_seller_id INT)
BEGIN
    SELECT (length * width * height) AS volume
    FROM containers
    WHERE seller_id = in_seller_id
    ORDER BY container_id DESC
    LIMIT 1;
END $$

DELIMITER ;



-- product //////////////////////////////////////////////////////////////////////////////////////////////

DELIMITER //

CREATE PROCEDURE insert_product(
    IN p_seller_id INT,
    IN p_length FLOAT,
    IN p_width FLOAT,
    IN p_height FLOAT,
    IN p_unit_price FLOAT
)
BEGIN
    DECLARE product_volume FLOAT;
    DECLARE container_volume FLOAT;
    DECLARE units_fit INT;
    DECLARE total_cost FLOAT;

    -- Calculate product volume
    SET product_volume = p_length * p_width * p_height;

    -- Get latest container for seller
    SELECT (length * width * height) INTO container_volume
    FROM containers
    WHERE seller_id = p_seller_id
    ORDER BY container_id DESC
    LIMIT 1;

    -- Calculate fit and cost
    SET units_fit = FLOOR(container_volume / product_volume);
    SET total_cost = units_fit * p_unit_price;

    -- Insert product
    INSERT INTO products (seller_id, length, width, height, unit_price)
    VALUES (p_seller_id, p_length, p_width, p_height, p_unit_price);

    -- Return separately
     SELECT units_fit, total_cost AS total_product_cost;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE get_products_by_seller(
    IN p_seller_id INT
)
BEGIN
    SELECT product_id, length, width, height, unit_price,
           (length * width * height) AS product_volume_m3
    FROM products
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;


DELIMITER //
CREATE PROCEDURE get_all_products()
BEGIN
    SELECT * FROM products;
END;
//
DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_product_length(
    IN p_product_id INT,
    IN p_length FLOAT
)
BEGIN
    DECLARE seller_id INT;
    DECLARE p_width FLOAT;
    DECLARE p_height FLOAT;
    DECLARE unit_price FLOAT;
    DECLARE product_volume FLOAT;
    DECLARE container_volume FLOAT;
    DECLARE units_fit INT;
    DECLARE total_cost FLOAT;

    SELECT seller_id, width, height, unit_price
    INTO seller_id, p_width, p_height, unit_price
    FROM products WHERE product_id = p_product_id;

    UPDATE products SET length = p_length WHERE product_id = p_product_id;

    SET product_volume = p_length * p_width * p_height;

    SELECT (length * width * height)
    INTO container_volume
    FROM containers
    WHERE seller_id = seller_id
    ORDER BY container_id DESC LIMIT 1;

    SET units_fit = FLOOR(container_volume / product_volume);
    SET total_cost = units_fit * unit_price;

     SELECT units_fit, total_cost AS total_product_cost;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_product_width(
    IN p_product_id INT,
    IN p_width FLOAT
)
BEGIN
    DECLARE seller_id INT;
    DECLARE p_length FLOAT;
    DECLARE p_height FLOAT;
    DECLARE unit_price FLOAT;
    DECLARE product_volume FLOAT;
    DECLARE container_volume FLOAT;
    DECLARE units_fit INT;
    DECLARE total_cost FLOAT;

    SELECT seller_id, length, height, unit_price
    INTO seller_id, p_length, p_height, unit_price
    FROM products WHERE product_id = p_product_id;

    UPDATE products SET width = p_width WHERE product_id = p_product_id;

    SET product_volume = p_length * p_width * p_height;

    SELECT (length * width * height)
    INTO container_volume
    FROM containers
    WHERE seller_id = seller_id
    ORDER BY container_id DESC LIMIT 1;

    SET units_fit = FLOOR(container_volume / product_volume);
    SET total_cost = units_fit * unit_price;

  SELECT units_fit, total_cost AS total_product_cost;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_product_height(
    IN p_product_id INT,
    IN p_height FLOAT
)
BEGIN
    DECLARE seller_id INT;
    DECLARE p_length FLOAT;
    DECLARE p_width FLOAT;
    DECLARE unit_price FLOAT;
    DECLARE product_volume FLOAT;
    DECLARE container_volume FLOAT;
    DECLARE units_fit INT;
    DECLARE total_cost FLOAT;

    SELECT seller_id, length, width, unit_price
    INTO seller_id, p_length, p_width, unit_price
    FROM products WHERE product_id = p_product_id;

    UPDATE products SET height = p_height WHERE product_id = p_product_id;

    SET product_volume = p_length * p_width * p_height;

    SELECT (length * width * height)
    INTO container_volume
    FROM containers
    WHERE seller_id = seller_id
    ORDER BY container_id DESC LIMIT 1;

    SET units_fit = FLOOR(container_volume / product_volume);
    SET total_cost = units_fit * unit_price;

 SELECT units_fit, total_cost AS total_product_cost;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE update_product_price(
    IN p_product_id INT,
    IN p_price FLOAT
)
BEGIN
    DECLARE seller_id INT;
    DECLARE p_length FLOAT;
    DECLARE p_width FLOAT;
    DECLARE p_height FLOAT;
    DECLARE product_volume FLOAT;
    DECLARE container_volume FLOAT;
    DECLARE units_fit INT;
    DECLARE total_cost FLOAT;

    SELECT seller_id, length, width, height
    INTO seller_id, p_length, p_width, p_height
    FROM products WHERE product_id = p_product_id;

    UPDATE products SET unit_price = p_price WHERE product_id = p_product_id;

    SET product_volume = p_length * p_width * p_height;

    SELECT (length * width * height)
    INTO container_volume
    FROM containers
    WHERE seller_id = seller_id
    ORDER BY container_id DESC LIMIT 1;

    SET units_fit = FLOOR(container_volume / product_volume);
    SET total_cost = units_fit * p_price;

 SELECT units_fit, total_cost AS total_product_cost;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE delete_product(
    IN p_product_id INT
)
BEGIN
    DELETE FROM products
    WHERE product_id = p_product_id;
END //

DELIMITER ;


-- shipping //////////////////////////////////////////////////////////////////////////////////////////////-- /////// 

DELIMITER //

CREATE PROCEDURE insert_shipping_details(
    IN p_seller_id INT,
    IN p_ocean_freight FLOAT,
    IN p_rent_per_day FLOAT,
    IN p_num_days INT,
    IN p_port_handling FLOAT,
    IN p_inland_transport FLOAT,
    IN p_insurance FLOAT
)
BEGIN
    DECLARE total_shipping FLOAT;

    -- Calculate total shipping cost
    SET total_shipping = p_ocean_freight + (p_rent_per_day * p_num_days)
                         + p_port_handling + p_inland_transport + p_insurance;

    -- Insert into shipping_costs table
    INSERT INTO shipping_costs (
        seller_id, ocean_freight, rent_per_day, num_days,
        port_handling, inland_transport, insurance
    )
    VALUES (
        p_seller_id, p_ocean_freight, p_rent_per_day, p_num_days,
        p_port_handling, p_inland_transport, p_insurance
    );

    -- Return total_shipping_cost as per SRS
    SELECT total_shipping AS total_shipping_cost;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE get_shipping_by_seller(
    IN p_seller_id INT
)
BEGIN
    SELECT shipping_id, ocean_freight, rent_per_day, num_days,
           port_handling, inland_transport, insurance,
           ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
           AS total_shipping_cost
    FROM shipping_costs
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;

DELIMITER //
CREATE PROCEDURE get_all_shipping_costs()
BEGIN
    SELECT * FROM shipping_costs;
END;
//
DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_shipping_ocean_freight(
    IN p_shipping_id INT,
    IN p_ocean_freight FLOAT
)
BEGIN
    UPDATE shipping_costs SET ocean_freight = p_ocean_freight
    WHERE shipping_id = p_shipping_id;

    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    AS total_shipping_cost
    FROM shipping_costs
    WHERE shipping_id = p_shipping_id;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_shipping_rent_per_day(
    IN p_shipping_id INT,
    IN p_rent_per_day FLOAT
)
BEGIN
    UPDATE shipping_costs SET rent_per_day = p_rent_per_day
    WHERE shipping_id = p_shipping_id;

    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    AS total_shipping_cost
    FROM shipping_costs
    WHERE shipping_id = p_shipping_id;
END //

DELIMITER ;



DELIMITER //

CREATE PROCEDURE update_shipping_num_days(
    IN p_shipping_id INT,
    IN p_num_days INT
)
BEGIN
    UPDATE shipping_costs SET num_days = p_num_days
    WHERE shipping_id = p_shipping_id;

    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    AS total_shipping_cost
    FROM shipping_costs
    WHERE shipping_id = p_shipping_id;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_shipping_port_handling(
    IN p_shipping_id INT,
    IN p_port_handling FLOAT
)
BEGIN
    UPDATE shipping_costs SET port_handling = p_port_handling
    WHERE shipping_id = p_shipping_id;

    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    AS total_shipping_cost
    FROM shipping_costs
    WHERE shipping_id = p_shipping_id;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_shipping_inland_transport(
    IN p_shipping_id INT,
    IN p_inland_transport FLOAT
)
BEGIN
    UPDATE shipping_costs SET inland_transport = p_inland_transport
    WHERE shipping_id = p_shipping_id;

    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    AS total_shipping_cost
    FROM shipping_costs
    WHERE shipping_id = p_shipping_id;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_shipping_insurance(
    IN p_shipping_id INT,
    IN p_insurance FLOAT
)
BEGIN
    UPDATE shipping_costs SET insurance = p_insurance
    WHERE shipping_id = p_shipping_id;

    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    AS total_shipping_cost
    FROM shipping_costs
    WHERE shipping_id = p_shipping_id;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE delete_shipping(
    IN p_shipping_id INT
)
BEGIN
    DELETE FROM shipping_costs
    WHERE shipping_id = p_shipping_id;
END //

DELIMITER ;

-- taxes /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

DELIMITER //

CREATE PROCEDURE insert_tax_details(
    IN p_seller_id INT,
    IN p_gst_percent FLOAT,
    IN p_service_tax FLOAT
)
BEGIN
    DECLARE total_product_cost FLOAT;
    DECLARE total_shipping_cost FLOAT;
    DECLARE gst_amt FLOAT;
    DECLARE service_tax_amt FLOAT;

    -- Get latest product cost
    SELECT length * width * height * FLOOR(
        (SELECT length * width * height 
         FROM containers 
         WHERE seller_id = p_seller_id 
         ORDER BY container_id DESC LIMIT 1) /
        (length * width * height)
    ) INTO total_product_cost
    FROM products 
    WHERE seller_id = p_seller_id
    ORDER BY product_id DESC
    LIMIT 1;

    -- Get latest shipping cost
    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    INTO total_shipping_cost
    FROM shipping_costs
    WHERE seller_id = p_seller_id
    ORDER BY shipping_id DESC
    LIMIT 1;

    -- Calculate taxes
    SET gst_amt = (p_gst_percent / 100) * (total_product_cost + total_shipping_cost);
    SET service_tax_amt = (p_service_tax / 100) * (total_product_cost + total_shipping_cost);

    -- Insert into taxes table
    INSERT INTO taxes (seller_id, gst_percent, service_tax)
    VALUES (p_seller_id, p_gst_percent, p_service_tax);

    -- Return separately
    SELECT gst_amt AS gst_amount;
    SELECT service_tax_amt AS service_tax_amount;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE get_tax_by_seller(
    IN p_seller_id INT
)
BEGIN
    SELECT tax_id, gst_percent, service_tax
    FROM taxes
    WHERE seller_id = p_seller_id;
END //

DELIMITER ;




DELIMITER //

CREATE PROCEDURE update_gst_percent(
    IN p_tax_id INT,
    IN p_gst_percent FLOAT
)
BEGIN
    DECLARE seller_id INT;
    DECLARE total_product_cost FLOAT;
    DECLARE total_shipping_cost FLOAT;
    DECLARE gst_amt FLOAT;

    -- Get seller_id
    SELECT seller_id INTO seller_id
    FROM taxes WHERE tax_id = p_tax_id;

    -- Update GST%
    UPDATE taxes SET gst_percent = p_gst_percent
    WHERE tax_id = p_tax_id;

    -- Get latest product cost
    SELECT length * width * height * FLOOR(
        (SELECT length * width * height 
         FROM containers 
         WHERE seller_id = seller_id
         ORDER BY container_id DESC LIMIT 1) /
        (length * width * height)
    ) INTO total_product_cost
    FROM products
    WHERE seller_id = seller_id
    ORDER BY product_id DESC
    LIMIT 1;

    -- Get latest shipping cost
    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    INTO total_shipping_cost
    FROM shipping_costs
    WHERE seller_id = seller_id
    ORDER BY shipping_id DESC
    LIMIT 1;

    -- Calculate GST amount
    SET gst_amt = (p_gst_percent / 100) * (total_product_cost + total_shipping_cost);

    SELECT gst_amt AS gst_amount;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE update_service_tax(
    IN p_tax_id INT,
    IN p_service_tax FLOAT
)
BEGIN
    DECLARE seller_id INT;
    DECLARE total_product_cost FLOAT;
    DECLARE total_shipping_cost FLOAT;
    DECLARE service_tax_amt FLOAT;

    -- Get seller_id
    SELECT seller_id INTO seller_id
    FROM taxes WHERE tax_id = p_tax_id;

    -- Update service tax
    UPDATE taxes SET service_tax = p_service_tax
    WHERE tax_id = p_tax_id;

    -- Get latest product cost
    SELECT length * width * height * FLOOR(
        (SELECT length * width * height 
         FROM containers 
         WHERE seller_id = seller_id
         ORDER BY container_id DESC LIMIT 1) /
        (length * width * height)
    ) INTO total_product_cost
    FROM products
    WHERE seller_id = seller_id
    ORDER BY product_id DESC
    LIMIT 1;

    -- Get latest shipping cost
    SELECT ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    INTO total_shipping_cost
    FROM shipping_costs
    WHERE seller_id = seller_id
    ORDER BY shipping_id DESC
    LIMIT 1;

    -- Calculate Service Tax amount
    SET service_tax_amt = (p_service_tax / 100) * (total_product_cost + total_shipping_cost);

    SELECT service_tax_amt AS service_tax_amount;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE delete_tax(
    IN p_tax_id INT
)
BEGIN
    DELETE FROM taxes
    WHERE tax_id = p_tax_id;
END //

DELIMITER ;



DELIMITER $$

CREATE PROCEDURE get_base_amount(IN s_id INT)
BEGIN
    DECLARE product_cost DECIMAL(10,2) DEFAULT 0;
    DECLARE shipping_cost DECIMAL(10,2) DEFAULT 0;
    DECLARE base_amount DECIMAL(10,2) DEFAULT 0;

    DECLARE p_length DECIMAL(10,2);
    DECLARE p_width DECIMAL(10,2);
    DECLARE p_height DECIMAL(10,2);
    DECLARE v_unit_price DECIMAL(10,2);
    DECLARE p_volume DECIMAL(10,2) DEFAULT 0;
    DECLARE c_volume DECIMAL(10,2) DEFAULT 0;
    DECLARE unit_fit INT DEFAULT 0;

    -- Handle missing data
    DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

    -- Get latest product
    SELECT p.length, p.width, p.height, p.unit_price
    INTO p_length, p_width, p_height, v_unit_price
    FROM products p
    WHERE p.seller_id = s_id
    ORDER BY p.product_id DESC
    LIMIT 1;

    IF p_length IS NOT NULL AND p_width IS NOT NULL AND p_height IS NOT NULL THEN
        SET p_volume = p_length * p_width * p_height;
    END IF;

    -- Get latest container volume
    SELECT c.length * c.width * c.height
    INTO c_volume
    FROM containers c
    WHERE c.seller_id = s_id
    ORDER BY c.container_id DESC
    LIMIT 1;

    -- Calculate how many units fit
    SET unit_fit = IF(p_volume > 0, FLOOR(c_volume / p_volume), 0);

    -- Calculate product cost
    SET product_cost = v_unit_price * unit_fit;

    -- Get latest shipping cost
    SELECT 
        ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    INTO shipping_cost
    FROM shipping_costs
    WHERE seller_id = s_id
    ORDER BY shipping_id DESC
    LIMIT 1;

    -- Final base amount
    SET base_amount = IFNULL(product_cost, 0) + IFNULL(shipping_cost, 0);

    -- Return base amount as result
    SELECT ROUND(base_amount, 2) AS base_amount;
END$$

DELIMITER ;

-- billing /////////////////////////////////////////////////////////////////////--

DELIMITER $$

CREATE PROCEDURE generate_billing_summary(IN p_seller_id INT)
BEGIN
    -- Declare variables
    DECLARE product_cost DECIMAL(10,2) DEFAULT 0;
    DECLARE shipping_cost DECIMAL(10,2) DEFAULT 0;
    DECLARE gst_percent DECIMAL(5,2) DEFAULT 0;
    DECLARE service_tax_percent DECIMAL(5,2) DEFAULT 0;
    DECLARE gst_amount DECIMAL(10,2) DEFAULT 0;
    DECLARE service_tax_amount DECIMAL(10,2) DEFAULT 0;
    DECLARE final_total DECIMAL(10,2) DEFAULT 0;

    DECLARE p_length DECIMAL(10,2);
    DECLARE p_width DECIMAL(10,2);
    DECLARE p_height DECIMAL(10,2);
    DECLARE p_volume DECIMAL(10,2) DEFAULT 0;
    DECLARE c_volume DECIMAL(10,2) DEFAULT 0;
    DECLARE v_unit_price DECIMAL(10,2);
    DECLARE units_fit INT DEFAULT 0;

    -- Handle missing data
    DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

    -- Get latest product info
    SELECT p.length, p.width, p.height, p.unit_price
    INTO p_length, p_width, p_height, v_unit_price
    FROM products p
    WHERE p.seller_id = p_seller_id
    ORDER BY p.product_id DESC
    LIMIT 1;

    IF p_length IS NOT NULL AND p_width IS NOT NULL AND p_height IS NOT NULL THEN
        SET p_volume = p_length * p_width * p_height;
    END IF;

    -- Get latest container volume
    SELECT c.length * c.width * c.height
    INTO c_volume
    FROM containers c
    WHERE c.seller_id = p_seller_id
    ORDER BY c.container_id DESC
    LIMIT 1;

    -- Calculate number of units that fit
    SET units_fit = IF(p_volume > 0, FLOOR(c_volume / p_volume), 0);

    -- Calculate product cost
    SET product_cost = v_unit_price * units_fit;

    -- Get latest shipping cost
    SELECT 
        ocean_freight + (rent_per_day * num_days) + port_handling + inland_transport + insurance
    INTO shipping_cost
    FROM shipping_costs
    WHERE seller_id = p_seller_id
    ORDER BY shipping_id DESC
    LIMIT 1;

    -- Get latest tax percentages
    SELECT t.gst_percent, t.service_tax
    INTO gst_percent, service_tax_percent
    FROM taxes t
    WHERE t.seller_id = p_seller_id
    ORDER BY t.tax_id DESC
    LIMIT 1;

    -- Calculate tax amounts
    SET gst_amount = (IFNULL(gst_percent, 0) / 100) * (product_cost + shipping_cost);
    SET service_tax_amount = (IFNULL(service_tax_percent, 0) / 100) * (product_cost + shipping_cost);

    -- Final billing total
    SET final_total = product_cost + shipping_cost + gst_amount + service_tax_amount;

    -- Insert into billing table
    INSERT INTO billing (
        seller_id, total_product, total_shipping,
        gst_amount, service_tax_amt, final_total
    ) VALUES (
        p_seller_id, product_cost, shipping_cost,
        gst_amount, service_tax_amount, final_total
    );

    -- Output summary for testing
    SELECT 
        ROUND(product_cost, 2) AS total_product,
        ROUND(shipping_cost, 2) AS total_shipping,
        ROUND(gst_amount, 2) AS gst_amount,
        ROUND(service_tax_amount, 2) AS service_tax_amount,
        ROUND(final_total, 2) AS final_total;
END$$

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE show_billing_summary(IN p_seller_id INT)
BEGIN
    SELECT 
        bill_id,
        seller_id,
        total_product,
        total_shipping,
        gst_amount,
        service_tax_amt,
        final_total,
        date_generated
    FROM billing
    WHERE seller_id = p_seller_id
    ORDER BY date_generated DESC;
END$$

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE delete_billing_by_id(IN p_bill_id INT)
BEGIN
    DELETE FROM billing WHERE bill_id = p_bill_id;
END$$

DELIMITER ;



 









 












































































 
