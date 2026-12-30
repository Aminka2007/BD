DROP SCHEMA IF EXISTS school CASCADE;
CREATE SCHEMA school;

--1. CATEGORY
CREATE TABLE school.category (
    category_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

--2. INSTRUCTOR
CREATE TABLE school.instructor (
    instructor_id INT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE
        CHECK (email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    bio TEXT
);

--3. STUDENT
CREATE TABLE school.student (
    student_id INT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE
        CHECK (email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    phone VARCHAR(16)
        CHECK (phone ~ '^\+[0-9]{11,15}$'),
    birth_date DATE CHECK (birth_date < CURRENT_DATE),
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--4. COURSE
CREATE TABLE school.course (
    course_id INT PRIMARY KEY,
    instructor_id INT NOT NULL REFERENCES school.instructor(instructor_id)
        ON DELETE RESTRICT,
    category_id INT NOT NULL REFERENCES school.category(category_id)
        ON DELETE RESTRICT,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('draft','active','archived'))
);

--5. MODULE
CREATE TABLE school.module (
    module_id INT PRIMARY KEY,
    course_id INT NOT NULL REFERENCES school.course(course_id)
        ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    order_num INT NOT NULL CHECK (order_num > 0)
);

--6. LESSON
CREATE TABLE school.lesson (
    lesson_id INT PRIMARY KEY,
    module_id INT NOT NULL REFERENCES school.module(module_id)
        ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    content TEXT,
    duration INTERVAL NOT NULL CHECK (duration > INTERVAL '0')
);

--7. HOMEWORK
CREATE TABLE school.homework (
    homework_id INT PRIMARY KEY,
    lesson_id INT NOT NULL REFERENCES school.lesson(lesson_id)
        ON DELETE CASCADE,
    task TEXT NOT NULL,
    deadline TIMESTAMP NOT NULL
);

--8. ENROLLMENT
CREATE TABLE school.enrollment (
    enrollment_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES school.student(student_id)
        ON DELETE CASCADE,
    course_id INT NOT NULL REFERENCES school.course(course_id)
        ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('active','completed','dropped')),
    enrolled_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_enrollment UNIQUE (student_id, course_id)
);

--9. SUBMISSION
CREATE TABLE school.submission (
    submission_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES school.student(student_id)
        ON DELETE CASCADE,
    homework_id INT NOT NULL REFERENCES school.homework(homework_id)
        ON DELETE CASCADE,
    answer TEXT NOT NULL,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_submission UNIQUE (student_id, homework_id)
);

--10. REVIEW
CREATE TABLE school.review (
    review_id INT PRIMARY KEY,
    submission_id INT NOT NULL UNIQUE REFERENCES school.submission(submission_id)
        ON DELETE CASCADE,
    instructor_id INT NOT NULL REFERENCES school.instructor(instructor_id)
        ON DELETE RESTRICT,
    grade INT NOT NULL CHECK (grade BETWEEN 1 AND 10),
    feedback TEXT,
    checked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--11. TRANSACTION
CREATE TABLE school.transaction (
    transaction_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES school.student(student_id)
        ON DELETE CASCADE,
    course_id INT NOT NULL REFERENCES school.course(course_id)
        ON DELETE RESTRICT,
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('pending','success','failed')),
    paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--12. CERTIFICATE
CREATE TABLE school.certificate (
    certificate_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES school.student(student_id)
        ON DELETE CASCADE,
    course_id INT NOT NULL REFERENCES school.course(course_id)
        ON DELETE RESTRICT,
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cert_link VARCHAR(255) NOT NULL UNIQUE,
    CONSTRAINT uq_certificate UNIQUE (student_id, course_id)
);