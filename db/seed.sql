-- 5 clinics
INSERT INTO clinics (name, area, city, phone, opening_hours) VALUES
('Lotus Clinic Care',      'Banjara Hills',  'Hyderabad', '+91 40 1111 0001', '09:00-21:00'),
('Green Leaf Clinic',      'Madhapur',       'Hyderabad', '+91 40 1111 0002', '08:00-20:00'),
('CityCare Polyclinic',    'Jubilee Hills',  'Hyderabad', '+91 40 1111 0003', '09:00-19:00'),
('Sunrise Health Centre',  'Gachibowli',     'Hyderabad', '+91 40 1111 0004', '10:00-22:00'),
('Riverside Medical',      'Beach Road',     'Visakhapatnam', '+91 891 222 0005', '09:00-18:00');

-- 15 doctors
INSERT INTO doctors (clinic_id, name, speciality, fee, languages) VALUES
(1, 'Dr. Anita Rao',           'Dermatology',        800,  'English,Telugu,Hindi'),
(1, 'Dr. Vikram Sharma',       'General Physician',  400,  'English,Hindi'),
(1, 'Dr. Meera Iyer',          'Gynaecology',        900,  'English,Telugu'),
(2, 'Dr. Arjun Reddy',         'Cardiology',         1200, 'English,Telugu'),
(2, 'Dr. Priya Nair',          'Dermatology',        750,  'English,Malayalam,Hindi'),
(2, 'Dr. Suresh Kumar',        'Orthopaedics',       700,  'English,Telugu'),
(3, 'Dr. Kavya Menon',         'Paediatrics',        600,  'English,Malayalam'),
(3, 'Dr. Ravi Teja',           'General Physician',  350,  'English,Telugu'),
(3, 'Dr. Lakshmi Devi',        'Gynaecology',        850,  'English,Telugu,Hindi'),
(4, 'Dr. Imran Ahmed',         'Neurology',          1500, 'English,Urdu,Hindi'),
(4, 'Dr. Sneha Patel',         'Dermatology',        700,  'English,Hindi,Gujarati'),
(4, 'Dr. Karthik Subramanian', 'Orthopaedics',       800,  'English,Tamil'),
(5, 'Dr. Srinivas Rao',        'Paediatrics',        500,  'English,Telugu'),
(5, 'Dr. Haritha Varma',       'Cardiology',         1000, 'English,Telugu,Hindi'),
(5, 'Dr. Naveen Kumar',        'General Physician',  300,  'English,Telugu');

-- 5 test patients
INSERT INTO patients (name, email, phone) VALUES
('Test Patient One',   'patient1@example.com', '+91 90000 00001'),
('Test Patient Two',   'patient2@example.com', '+91 90000 00002'),
('Test Patient Three', 'patient3@example.com', '+91 90000 00003'),
('Test Patient Four',  'patient4@example.com', '+91 90000 00004'),
('Test Patient Five',  'patient5@example.com', '+91 90000 00005');

-- Free slots: every doctor, 14 days, 10:00-12:00 and 16:00-18:00 (IST)
INSERT INTO slots (doctor_id, start_time, end_time, status)
SELECT d.doctor_id,
       ts AT TIME ZONE 'Asia/Kolkata',
       (ts + INTERVAL '1 hour') AT TIME ZONE 'Asia/Kolkata',
       'free'
FROM doctors d
CROSS JOIN generate_series(
    (CURRENT_DATE + 1)::timestamp + INTERVAL '10 hours',
    (CURRENT_DATE + 14)::timestamp + INTERVAL '18 hours',
    INTERVAL '1 hour'
) AS ts
WHERE EXTRACT(HOUR FROM ts) IN (10, 11, 16, 17);