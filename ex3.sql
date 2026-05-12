-- xóa thủ tục nếu đã tồn tại
drop procedure if exists processMedicineDispensing;

-- tạo thủ tục cấp phát thuốc
DELIMITER //

create procedure processMedicineDispensing(
    in p_patient_id int,
    in p_medicine_id int,
    in p_quantity int,
    out p_message varchar(255)
)
begin
    -- khai báo các biến cần thiết
    declare v_stock int;
    declare v_price decimal(18,2);
    declare v_total_cost decimal(18,2);

    -- lấy thông tin tồn kho và đơn giá thuốc
    select stock, price into v_stock, v_price 
    from medicines 
    where medicine_id = p_medicine_id;

    -- tính tổng tiền thuốc cấp phát
    set v_total_cost = p_quantity * v_price;

    -- bắt đầu giao dịch
    start transaction;

    -- kiểm tra ràng buộc tồn kho
    if v_stock >= p_quantity then
        -- bước 1: trừ tồn kho thuốc
        update medicines 
        set stock = stock - p_quantity 
        where medicine_id = p_medicine_id;

        -- bước 2: cộng dồn vào tổng công nợ bệnh nhân
        update patient_invoices 
        set total_due = total_due + v_total_cost 
        where patient_id = p_patient_id;

        -- xác nhận giao dịch thành công
        commit;
        set p_message = 'đã cấp phát thành công';
    else
        -- hoàn tác nếu không đủ hàng trong kho
        rollback;
        set p_message = 'lỗi: số lượng tồn kho không đủ';
    end if;

end //

DELIMITER ;