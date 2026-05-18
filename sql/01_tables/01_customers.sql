create Table customers {
  customer_id integer [primary key, increment]
  first_name varchar(50) [not null]
  last_name varchar(50) [not null]
  date_of_birth date [not null]
  national_id varchar(50) [unique, not null]
  phone varchar(20)
  email varchar(100) [unique]
  created_at timestamp [default: current_timestamp]
}