create database ss13b5;
use ss13b5;

create table patients (
    patient_id int primary key,
    patient_name varchar(100) not null
);

create table services (
    service_id int primary key,
    service_name varchar(100) not null,
    price decimal(10,2) not null
);

create table wallets (
    wallet_id int primary key auto_increment,
    patient_id int unique,
    balance decimal(10,2) default 0,
    status enum('Active', 'Inactive') default 'Active',

    foreign key (patient_id)
    references patients(patient_id)
);

create table service_usages (
    usage_id int primary key auto_increment,
    patient_id int,
    service_id int,
    actual_price decimal(10,2),
    usage_time datetime default current_timestamp,

    foreign key (patient_id)
    references patients(patient_id),

    foreign key (service_id)
    references services(service_id)
);

insert into patients(patient_id, patient_name)
values
	(101, 'Nguyễn Văn A'),
	(102, 'Trần Thị B'),
	(103, 'Lê Văn C');

insert into services(service_id, service_name, price)
values
	(1, 'Khám tổng quát', 200000),
	(2, 'Xét nghiệm máu', 50000),
	(3, 'Siêu âm', 150000);

insert into wallets(patient_id, balance, status)
values
	(101, 500000, 'Active'),
	(102, 300000, 'Inactive'),
	(103, 50000, 'Active');

delimiter //

create trigger before_service_usages_insert
before insert on service_usages
for each row
begin
    declare v_price decimal(10,2);
    declare v_balance decimal(10,2);
    declare v_wallet_status varchar(20);

    select price
    into v_price
    from services
    where service_id = new.service_id;

    select balance, status
    into v_balance, v_wallet_status
    from wallets
    where patient_id = new.patient_id;

    set new.actual_price = v_price;

    if v_wallet_status = 'Inactive' then
        signal sqlstate '45000'
        set message_text = 'Thất bại: Ví trả trước đang bị khóa';
    end if;

    if v_balance < v_price then
        signal sqlstate '45000'
        set message_text = 'Thất bại: Số dư ví không đủ để thanh toán';
    end if;

    update wallets
    set balance = balance - v_price
    where patient_id = new.patient_id;

end//

delimiter ;

insert into service_usages(patient_id, service_id)
values
	(101, 1);

select *
from wallets
where patient_id = 101;

insert into service_usages(patient_id, service_id)
values
	(102, 1);

insert into service_usages(patient_id, service_id)
values
	(103, 1);

select * from service_usages;

select * from wallets;