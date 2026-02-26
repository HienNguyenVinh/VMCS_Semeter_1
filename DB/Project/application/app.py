import streamlit as st
import pandas as pd
import mysql.connector
from mysql.connector import Error
import datetime
import threading
import time
import random

def get_db_connection():
    try:
        conn = mysql.connector.connect(
            host='localhost',
            database='bank_db',
            user='root',       
            password='hien1972003'
        )
        return conn
    except Error as e:
        st.error(f"Connect to db error: {e}")
        return None

st.set_page_config(page_title="Bank Management System", layout="wide")
st.title("Bank Management System - Bank DB")

menu = ["1. Transactions", 
        "2. Interest Calculation", 
        "3. Bank Statement", 
        "4. Staff Salary", 
        "5. Concurrency Control",
        "6. SQL Editor"]
choice = st.sidebar.selectbox("Chọn chức năng", menu)

# Transactions
if choice == "1. Transactions":
    st.header("Money transfer transaction")
    
    if 'transaction_done' not in st.session_state:
        st.session_state.transaction_done = False

    with st.form("transaction_form"):
        from_acc = st.text_input("From Account Number:")
        to_acc = st.text_input("To Account Number:")
        amount = st.number_input("Amount:", min_value=0.0, step=100.0)
        staff_id = st.number_input("Staff ID:", min_value=1, step=1)
        submit_btn = st.form_submit_button("Execute")
        
    if submit_btn:
        if st.session_state.transaction_done:
            st.warning("This transaction is being processed or has been completed. Please do not click again!")
        if amount == 0:
            st.error("Transaction Error: Amount must be a positive number!")
        else:
            conn = get_db_connection()
            if conn:
                try:
                    cursor = conn.cursor()
                    
                    cursor.callproc('PerformTransfer', (from_acc, to_acc, amount, staff_id))
                    
                    st.success(f"Transaction success! Tranfered {amount} from {from_acc} to {to_acc}.")
                    st.session_state.transaction_done = True
                except Error as e:
                    st.error(f"Transaction error: {e.msg}")
                    st.session_state.transaction_done = False
                finally:
                    cursor.close()
                    conn.close()

elif choice == "2. Interest Calculation":
    st.header("Calculate and update interest rates monthly.")
    st.info("Call stored procedure `CalculateMonthlyInterest`")
    
    if st.button("Calculate"):
        conn = get_db_connection()
        if conn:
            try:
                cursor = conn.cursor()
                cursor.callproc('CalculateMonthlyInterest')
                st.success("Finished!")
            except Error as e:
                st.error(f"Error: {e.msg}")
            finally:
                cursor.close()
                conn.close()

elif choice == "3. Bank Statement":
    st.header("Bank Statement")
    
    acc_num = st.text_input("Account number:")
    year = st.text_input("Year:")
    if st.button("Print statement"):
        conn = get_db_connection()
        if conn:
            query = """
                SELECT ID, Type, Amount, Time, FromAccount, ToAccount, StaffID 
                FROM Transaction 
                WHERE (FromAccount = %s OR ToAccount = %s) 
                  AND YEAR(Time) = %s
                ORDER BY Time ASC
            """
            df = pd.read_sql(query, conn, params=(acc_num, acc_num, year))
            if not df.empty:
                st.write(f"### Account statement: {acc_num}")
                st.dataframe(df, use_container_width=True)
            else:
                st.warning(f"There were no transactions in {year} for this account.")
            conn.close()


elif choice == "4. Staff Salary":
    st.header("Staff Salary")
        
    st.markdown("""
    **Salary Calculation Mechanism (Standard 26 working days):** `Monthly Salary = [(Basic Salary + Allowances) / 26] × Actual Number of Working Days`
    """)
    
    col1, col2 = st.columns(2)
    with col1:
        month = st.selectbox("Month", list(range(1, 13)))
    with col2:
        year = st.selectbox("Year", [2023, 2024, 2025, 2026])
        
    if st.button("Create Salary Table"):
        conn = get_db_connection()
        if conn:
            try:
                cursor = conn.cursor(dictionary=True)

                cursor.callproc('GenerateStaffSalary', (month, year))
                
                df = None
                for result in cursor.stored_results():
                    rows = result.fetchall()
                    if rows:
                        df = pd.DataFrame(rows)
                
                if df is not None and not df.empty:
                    st.dataframe(df.style.format({
                        "BaseSalary": "{:,.2f}",
                        "Allowance": "{:,.2f}",
                        "TotalSalary": "{:,.2f}"
                    }), use_container_width=True)
                else:
                    st.warning("No attendance/payroll data was found for this month.")
            except Error as e:
                st.error(f"Error while retrival salary data: {e.msg}")
            finally:
                cursor.close()
                conn.close()


elif choice == "5. Concurrency Control":
    st.header("Concurrency Scenarios")
    
    scenario = st.radio("Choose scenarios:", (
        "1. Read and write transactions at the same time on one table",
        "2. Write and write transactions at the same time on one table",
        "3. Read and update transactions at the same time on one row in one table",
        "4. Update and update transactions at the same time on one row in one table"
    ))

    def run_concurrent_threads(func1, func2):
        t1 = threading.Thread(target=func1)
        t2 = threading.Thread(target=func2)
        t1.start()
        t2.start()
        t1.join()
        t2.join()
        st.success("Finish!")

    log_messages = []
    def log_msg(msg):
        log_messages.append(f"{datetime.datetime.now().strftime('%H:%M:%S.%f')[:-3]} | {msg}")

    if st.button("Run"):
        st.write(f"In progress: {scenario} ...")

        if "1. Read and write" in scenario:
            st.info("Scenario: Transaction 1 (T1) is reading the entire Account table, while Transaction 2 (T2) adds a new Account. InnoDB uses row-level locking, so T2 is not blocked by T1.")
            
            def tx1_read():
                conn = get_db_connection()
                cur = conn.cursor()
                conn.start_transaction(isolation_level='READ COMMITTED')
                log_msg("T1: Start counting the number of accounts (READ)...")
                time.sleep(2) 
                cur.execute("SELECT COUNT(*) FROM Account")
                count = cur.fetchone()[0]
                log_msg(f"T1: Finished. There are {count} accounts.")
                conn.commit()
                conn.close()

            def tx2_write():
                conn = get_db_connection()
                cur = conn.cursor()
                conn.start_transaction()
                time.sleep(0.5)
                log_msg("T2: Start inserting new account (WRITE)...")
                new_id = random.randint(10000, 99999)
                acc_num = f"SIM{new_id}"
                cur.execute("INSERT INTO Account (ID, AccountNumber, Balance, CreateDate) VALUES (%s, %s, 500, CURDATE())", (new_id, acc_num))
                conn.commit()
                log_msg(f"T2: Create account success {acc_num}!")
                conn.close()

            run_concurrent_threads(tx1_read, tx2_write)

        elif "2. Write and write" in scenario:
            st.info("Scenario: T1 and T2 simultaneously insert data into the Account table (different rows). Both transactions will occur concurrently without being blocked by each other thanks to row-level locking.")
            
            def tx1_write():
                conn = get_db_connection()
                cur = conn.cursor()
                conn.start_transaction()
                log_msg("T1: Start insert to account A...")
                time.sleep(1)
                new_id = random.randint(100000, 199999)
                cur.execute("INSERT INTO Account (ID, AccountNumber, Balance) VALUES (%s, %s, 1000)", (new_id, f"W1_{new_id}"))
                conn.commit()
                log_msg("T1: Insert account A success.")
                conn.close()

            def tx2_write():
                conn = get_db_connection()
                cur = conn.cursor()
                conn.start_transaction()
                log_msg("T2: Start insert to account B...")
                time.sleep(1)
                new_id = random.randint(200000, 299999)
                cur.execute("INSERT INTO Account (ID, AccountNumber, Balance) VALUES (%s, %s, 2000)", (new_id, f"W2_{new_id}"))
                conn.commit()
                log_msg("T2: Insert account B success!")
                conn.close()

            run_concurrent_threads(tx1_write, tx2_write)

        elif "3. Read and update" in scenario:
            st.info("Scenario: T1 reads account ID=1 and locks it with `FOR SHARE` (Share Lock). T2 attempts to update account ID=1. T2 will be HIT (Blocked) until T1 commits the fix, only then will T2 be allowed to edit.")
            
            def tx1_read_lock():
                conn = get_db_connection()
                cur = conn.cursor()
                conn.start_transaction()
                log_msg("T1: Read account with ID=1")
                cur.execute("SELECT Balance FROM Account WHERE ID = 1 FOR SHARE")
                bal = cur.fetchone()
                if bal:
                    log_msg(f"T1: Currently holding the Share Lock on ID=1 (Balance: {bal[0]}).")
                else:
                    log_msg("T1: Not found account with ID=1.")
                
                time.sleep(3)
                conn.commit()
                log_msg("T1: Processing complete and Release Lock (Commit).")
                conn.close()

            def tx2_update():
                conn = get_db_connection()
                cur = conn.cursor()
                conn.start_transaction()
                time.sleep(0.5)
                log_msg("T2: Try to update account with ID=1")
    
                try:
                    cur.execute("UPDATE Account SET Balance = Balance + 10 WHERE ID = 1")
                    conn.commit()
                    log_msg("T2: UPDATE success! (After T1 release key)!")
                except Exception as e:
                    log_msg(f"T2 Error: {e}")
                finally:
                    conn.close()

            run_concurrent_threads(tx1_read_lock, tx2_update)
        
        if "Update and update" in scenario:
            st.info("Use row-level locking via `FOR UPDATE`. Transaction 2 must wait for Transaction 1 to complete, preventing data loss (Lost Update).")
            def tx1_update():
                c = get_db_connection()
                cur = c.cursor()
                c.start_transaction(isolation_level='READ COMMITTED')
                cur.execute("SELECT Balance FROM Account WHERE ID = 1 FOR UPDATE")
                time.sleep(2)
                cur.execute("UPDATE Account SET Balance = Balance - 100 WHERE ID = 1")
                c.commit()
                c.close()
                print("TX1 Updated!")

            def tx2_update():
                c = get_db_connection()
                cur = c.cursor()
                c.start_transaction(isolation_level='READ COMMITTED')
                time.sleep(0.5)
                cur.execute("SELECT Balance FROM Account WHERE ID = 1 FOR UPDATE") 
                cur.execute("UPDATE Account SET Balance = Balance - 50 WHERE ID = 1")
                c.commit()
                c.close()
                print("TX2 Updated!")

            run_concurrent_threads(tx1_update, tx2_update)

elif choice == "6. SQL Editor":
    sql_input = st.text_area("Input SQL code here:", height=200, 
                             placeholder="SELECT * FROM Account LIMIT 10;")

    col1, col2 = st.columns([1, 5])
    with col1:
        run_query = st.button("Execute")

    if run_query and sql_input:
        conn = get_db_connection()
        if conn:
            try:
                cursor = conn.cursor(dictionary=True)
                
                query_upper = sql_input.strip().upper()
                
                if query_upper.startswith("SELECT") or query_upper.startswith("SHOW") or query_upper.startswith("DESC"):
                    df = pd.read_sql(sql_input, conn)
                    if not df.empty:
                        st.success(f"Found {len(df)} results:")
                        st.dataframe(df, use_container_width=True)
                    else:
                        st.info("The query was successful, but no data was returned.")
                else:
                    cursor.execute(sql_input)
                    conn.commit()
                    st.success(f"Execution successful! Number of affected lines: {cursor.rowcount}")
                
            except Error as e:
                st.error(f"SQL Error: {e}")
            finally:
                cursor.close()
                conn.close()