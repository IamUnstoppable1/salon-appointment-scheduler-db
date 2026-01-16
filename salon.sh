#! /bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  # 1. แสดงรายการบริการ (Services)
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
  
  # ใช้ while read เพื่ออ่านค่าและจัดรูปแบบให้ถูกต้อง
  echo "$SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # 2. รับค่า service_id
  read SERVICE_ID_SELECTED

  # ตรวจสอบว่า ID ที่เลือกเป็นตัวเลขหรือไม่ (กัน Error)
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    # ถ้าไม่ใช่ตัวเลข ให้วนกลับไปถามใหม่
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # ตรวจสอบว่ามี Service ID นี้ในฐานข้อมูลจริงหรือไม่
    SERVICE_NAME_SELECTED=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

    # ถ้าไม่พบ Service (ค่าว่าง)
    if [[ -z $SERVICE_NAME_SELECTED ]]
    then
      MAIN_MENU "I could not find that service. What would you like today?"
    else
      # 3. ถ้าพบบริการ -> ถามเบอร์โทรศัพท์
      echo -e "\nWhat's your phone number?"
      read CUSTOMER_PHONE

      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

      # ถ้าไม่มีลูกค้าในระบบ
      if [[ -z $CUSTOMER_NAME ]]
      then
        echo -e "\nI don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME

        # บันทึกลูกค้าใหม่
        INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')") 
      fi

      # ดึง customer_id (ต้องดึงใหม่เสมอเพื่อให้ได้ ID ที่ถูกต้อง)
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

      # 4. ถามเวลานัดหมาย
      # ใช้ sed เพื่อลบช่องว่างหน้า-หลัง ออกจากชื่อบริการและชื่อลูกค้า (สำคัญมากสำหรับ Test)
      SERVICE_NAME_FORMATTED=$(echo $SERVICE_NAME_SELECTED | sed -r 's/^ *| *$//g')
      CUSTOMER_NAME_FORMATTED=$(echo $CUSTOMER_NAME | sed -r 's/^ *| *$//g')

      echo -e "\nWhat time would you like your $SERVICE_NAME_FORMATTED, $CUSTOMER_NAME_FORMATTED?"
      read SERVICE_TIME

      # 5. บันทึกการนัดหมาย
      INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

      # 6. ข้อความยืนยันสุดท้าย (Format ต้องเป๊ะ)
      echo -e "\nI have put you down for a $SERVICE_NAME_FORMATTED at $SERVICE_TIME, $CUSTOMER_NAME_FORMATTED."
    fi
  fi
}

MAIN_MENU