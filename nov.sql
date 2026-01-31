CREATE TABLE front_desk (
	id SERIAL PRIMARY KEY, 
	ime VARCHAR(30),
	prezime VARCHAR(40),
	aktiv BOOLEAN DEFAULT true,
	modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE plata (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
	front_id INT REFERENCES front_desk(id), 
	iznos NUMERIC NOT NULL , 
	isplata_data DATE DEFAULT CURRENT_DATE,  
	modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE OR REPLACE FUNCTION set_modified_timestamp() 
	RETURNs TRIGGER AS $$ 
	BEGIN 
		NEW.modified=CURRENT_TIMESTAMP;
		RETURN NEW;
	END; 
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_front_desk_modified 
	BEFORE 
		UPDATE ON front_desk 
		FOR EACH ROW 
		EXECUTE FUNCTION set_modified_timestamp();

CREATE TRIGGER trg_plata_modified 
	BEFORE 
		UPDATE ON plata
		FOR EACH ROW 
		EXECUTE FUNCTION set_modified_timestamp();
		
INSERT INTO front_desk (ime, prezime) VALUES 
('Luka', 'Stojanov'), ('Sofija', 'Nikolova'), ('Filip', 'Petrov'), ('Anja', 'Ristovska'),
('Marko', 'Ivanov'), ('Elena', 'Angelova'), ('Stefan', 'Dimov'), ('Mila', 'Georgieva'),
('Viktor', 'Kolev'), ('Sara', 'Kuzmanova'), ('Andrej', 'Jovanov'), ('Tea', 'Popova'),
('Mateo', 'Iliev'), ('Lana', 'Trajkovska'), ('David', 'Mitrev'), ('Nina', 'Vasileva'),
('Pavel', 'Bogdanov'), ('Iva', 'Dimitrova'), ('Nikola', 'Panev'), ('Maja', 'Simeonova');

UPDATE front_desk 
SET aktiv = (random() > 0.5);

SELECT * FROM front_desk where aktiv = true;

INSERT INTO plata (front_id, iznos)
SELECT id, 20000.00
FROM front_desk;


WITH active_front_desk AS (
    SELECT id, 20000.00 as default_iznos
    FROM front_desk
    WHERE aktiv = true
)

CREATE TABLE job_level ( depatment_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
	 dept_ime VARCHAR(100) UNIQUE NOT NULL, poceten_iznos NUMERIC (10,2) NOT NULL 
);


INSERT INTO job_level (dept_ime, poceten_iznos) VALUES
		( 'magacin', 24000.00),
		( 'covecki_resursi', 25000.00),
		( 'osiguruvanje', 23000.00),
		( 'higiena', 23000.00);

INSERT INTO plata  (front_id, iznos) 
	SELECT fd.id , jl.poceten_iznos 
	FROM front_desk fd 
	JOIN job_level jl ON fd.dept_ime = jl.dept_ime 
	WHERE fd.aktiv = true
	ON CONFLICT (front_id ) DO NOTHING;

ALTER TABLE front_desk ADD COLUMN dept_ime VARCHAR (100);

UPDATE front_desk SET dept_ime = (SELECT dept_ime FROM job_level ORDER BY RANDOM() + fd.id LIMIT 1)	;

SELECT * FROM front_desk;

WITH random_mapping AS (
	SELECT
	fd.id, 
		(SELECT jl.dept_ime FROM job_level jl ORDER BY RANDOM () LIMIT 1) as assigned_dept 
		FROM front_desk fd 
		)

UPDATE front_desk 
SET dept_ime = random_mapping.assigned_dept FROM random_mapping WHERE front_desk.id = random_mapping.id;

SELECT dept_ime, COUNT(*) 
FROM front_desk 
GROUP BY dept_ime;

ALTER TABLE plata ADD COLUMN datum TIMESTAMP DEFAULT CURENT_TIMESTAMP;

ALTER TABLE front_desk 
ADD CONSTRAINT fk_dept_ime
FOREIGN KEY (dept_ime) 
REFERENCES job_level(dept_ime)
ON UPDATE CASCADE;

ALTER TABLE plata 
ADD CONSTRAINT fk_plata_rabotnik
FOREIGN KEY (front_id) 
REFERENCES front_desk(id)
ON DELETE CASCADE;

SELECT * FROM plata;

CREATE OR REPLACE PROCEDURE isplateni_plati()
LANGUAGE plpgsql
AS $$ 
BEGIN 
    INSERT INTO plata (front_id, iznos, datum) 
    SELECT fd.id, jl.poceten_iznos, CURRENT_TIMESTAMP 
    FROM front_desk fd
    JOIN job_level jl ON fd.dept_ime = jl.dept_ime 
    WHERE fd.aktiv = TRUE 
    ON CONFLICT (front_id, datum) DO NOTHING;

    RAISE NOTICE 'Mesecna plata generirana za %', CURRENT_DATE;
END;
$$;


CALL isplateni_plati();
	 
