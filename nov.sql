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


SELECT * FROM plata;

SELECT f.ime, f.prezime, p.iznos, p.isplata_data
FROM front_desk f
JOIN plata p ON f.id = p.front_id;

INSERT INTO plata (front_id, iznos) VALUES 
(1, 20000.00), (2, 20000.00), (3, 20000.00), 
(4, 30000.50), (5, 29500.00), (6, 31000.75), 
(7, 28000.00), (8, 32000.25), (9, 27500.00), 
(10, 30500.60), (11, 29000.00), (12, 33000.45), 
(13, 28500.00), (14, 31500.90), (15, 30000.00), 
(16, 29800.35), (17, 34000.00), (18, 27000.15), 
(19, 31000.00), (20, 28500.55); 

SELECT id, front_id, iznos,  FROM plata;

SELECT * FROM front_desk;

SELECT * FROM plata;

CREATE OR REPLACE VIEW plata_vkalkulirana AS 
	SELECT 
		f.id AS vraboten_id,
		f.ime,
		f.prezime,
		f.aktiv, 
		p.iznos AS osnovna_plata,
			CASE 
			WHEN f.aktiv = true THEN p.iznos * 0.10
			ELSE 0 
		END AS bonus,
		(p.iznos +( CASE WHEN f.aktiv = true THEN p.iznos * 0.10 ELSE 0 END )) AS vkupna_plata,
		p.isplata_data 
	FROM front_desk f 
	JOIN plata p ON f.id = p.front_id;

	SELECT * FROM plata_vkalkulirana;
	

