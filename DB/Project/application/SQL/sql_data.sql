USE bank_db;

INSERT INTO Branch (ID, Name, Phone, Address) VALUES 
(1, 'Hanoi Central', '+842438251', '12 Trang Tien, Hanoi'),
(2, 'Bujumbura Lake', '+257222220', 'Av. du Large, Bujumbura'),
(3, 'Saigon District 1', '+842838292', '72 Le Thanh Ton, HCMC'),
(4, 'Gitega Hub', '+257224021', '13 Shatanya, Gitega'),
(5, 'Da Nang Beach', '+842363821', '102 Vo Nguyen Giap, Da Nang');

INSERT INTO `Position` (ID, Name, Description, BaseSalary) VALUES 
(1, 'Branch Manager', 'Oversees branch operations', 5500.00),
(2, 'Senior Teller', 'Customer cash operations', 2500.00),
(3, 'Loan Officer', 'Credit risk assessment', 3200.00),
(4, 'IT Support', 'Systems maintenance', 2800.00),
(5, 'Security Head', 'Facility safety', 2000.00);

INSERT INTO Services (ID, Des, StartDate, EndDate) VALUES 
(1, 'SMS Alert Pro', '2022-01-01', '2030-12-31'),
(2, 'International Trade', '2022-01-01', '2030-12-31'),
(3, 'Online Banking', '2022-06-15', '2029-06-15'),
(4, 'Priority Pass', '2023-01-01', '2031-01-01'),
(5, 'Safe Deposit Box', '2022-05-20', '2029-05-20');

INSERT INTO Customer (ID, Name, Address, Phone) VALUES 
(501, 'Vinh Hien', 'Ha dong Hanoi', '0911555666'), 
(502, 'Hoang Quoc Viet', 'Da Nang', '0955777888'),
(503, 'Vu Minh Tu', 'HCMC', '0933888999'), 
(504, 'Evelyne Irakoze', 'Zege Gitega', '71445566'),
(505, 'Guylain Ikaze', 'Rohero Bujumbura', '77223344'),
(506, 'Société Café Burundi', 'Ngozi', '22233445'),
(507, 'Tech Vietnam Ltd', 'Hai Phong', '02253888');

INSERT INTO Staff (ID, Name, DoB, Gender, Phone, Salary, BranchID, PositionID) VALUES 
(101, 'Nguyen Minh Anh', '1995-06-15', 'F', '090123456', 5800.00, 1, 1),
(102, 'Faustin Nyenimana', '2000-02-28', 'M', '79123456', 2600.00, 2, 2),
(103, 'Tran Hoang Nam', '1992-11-20', 'M', '091888999', 3300.00, 3, 3),
(104, 'Jessy Ikaze', '1988-12-25', 'F', '71999000', 2550.00, 4, 2),
(105, 'Pham Thuy Linh', '1995-03-10', 'F', '098777666', 2900.00, 5, 4);

INSERT INTO Individual (CustomerID, PersonalID, DoB) VALUES 
(501, 'ID-VN-992837', '1994-04-12'),
(503, 'ID-VN-112233', '1982-08-30'),
(504, 'ID-BI-554433', '1975-01-15'),
(505, 'ID-VN-776655', '1990-11-05');

INSERT INTO Company (CustomerID, TaxNumber, RepresentativeName) VALUES 
(502, 'TIN-BI-990011', 'Nguyen Chris'),
(506, 'TIN-BI-445566', 'Thierry Nkurunziza'),
(507, 'TIN-VN-223344', 'Le Van Duc');

INSERT INTO Account (ID, AccountNumber, Balance, CreateDate, CustomerID) VALUES 
(1001, 'VN-001', 5000.00, '2024-01-10', 501), 
(1002, 'VN-CO-01', 12000.00, '2025-01-15', 502),
(1003, 'VN-003', 1500.00, '2025-02-01', 503), 
(1004, 'BI-004', 30000.00, '2024-02-10', 504),
(1005, 'BI-005', 7500.00, '2023-03-05', 505),
(1006, 'BI-CO-01', 500000.00, '2022-11-20', 506),
(1007, 'VN-CO-02', 250000.00, '2022-12-05', 507);

INSERT INTO StaffPerformance (ID, StaffID, Duty, Date, Attendance) VALUES 
(1, 101, 'Quarterly Audit', '2024-01-15', 'Present'),
(2, 102, 'Counter Ops', '2024-01-16', 'Present'),
(3, 103, 'Loan Assessment', '2024-01-17', 'Present'),
(4, 104, 'System Check', '2024-01-18', 'Absent'),
(5, 105, 'Security Drill', '2024-01-19', 'Present');

INSERT INTO SavingAccount (AccountID, SavingRate, Term) VALUES 
(1001, 3.50, 12), 
(1002, 4.25, 24),
(1005, 3.00, 6);

INSERT INTO DebitAccount (AccountID, Term, InterestRate) VALUES 
(1003, 12, 0.05),
(1006, 24, 0.03);

INSERT INTO CreditAmount (AccountID, Rate, Term) VALUES 
(1004, 0.15, 36),
(1007, 0.12, 48);

INSERT INTO Loan (ID, Amount, InterestRate, StartDate, EndDate, AccountID) VALUES 
(2001, 150000.00, 6.5, '2025-01-01', '2030-01-01', 1002),
(2002, 5000.00, 8.0, '2025-05-10', '2031-05-10', 1001),
(2003, 200000.00, 5.5, '2025-06-01', '2035-06-01', 1006);

INSERT INTO Account_Services (AccountID, ServiceID) VALUES 
(1001, 1), (1001, 3), 
(1002, 2), (1002, 5),
(1004, 1), (1006, 2);

INSERT INTO `Transaction` (Type, Amount, Time, FromAccount, ToAccount, StaffID, LoanID) VALUES 
('Transfer', 100.00, '2024-02-01 10:00:00', 'VN-001', 'VN-003', 101, NULL),
('Loan Repayment', 1500.00, '2024-02-02 14:00:00', 'BI-005', 'BI-004', 103, 2001),
('Withdrawal', 200.00, '2024-02-03 09:30:00', 'BI-005', NULL, 102, NULL),
('Deposit', 5000.00, '2024-02-04 11:15:00', NULL, 'BI-004', 104, NULL),
('Transfer', 10000.00, '2024-02-05 16:45:00', 'BI-CO-01', 'VN-CO-02', 105, NULL);