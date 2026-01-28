CREATE TABLE plata (
id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY  , front_id INT REFERENCES front_desk(id), iznos NUMERIC NOT NULL , isplata_data DATE DEFAULT CURRENT_DATE);

DROP TABLE IF EXISTS plata;

SELECT id, ime  FROM front_desk;

INSERT INTO plata ( front_id , iznos )
VALUES 
	(1, 28.500 ),
	(2, 28.000),
	(3, 29.000);

SELECT front_desk.ime, front_desk.prezime, plata.iznos 
FROM front_desk  
JOIN plata ON front_desk.id = plata.front_id;

	SELECT * FROM plata;

CREATE TABLE front_desk (
	id SERIAL PRIMARY KEY, 
	ime VARCHAR(30),
	prezime VARCHAR(40),
	aktiv BOOLEAN DEFAULT true
);

INSERT INTO front_desk (ime, prezime, aktiv)
	VALUES	
	('Hristina', 'Stojceva', TRUE),
	('Bojan', 'Shavganovski', FALSE),
	('Dimitar', 'Miladinov', TRUE);


SELECT * FROM front_desk;

ALTER TABLE front_desk ADD COLUMN modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE plata ADD COLUMN modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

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

SELECT id,modified FROM plata WHERE id=1;

UPDATE plata SET iznos = iznos * 1000;

SELECT * FROM plata;

ALTER TABLE plata ALTER COLUMN iznos TYPE NUMERIC(12,2) USING iznos::numeric;

SELECT * FROM front_desk;

INSERT INTO front_desk (ime, prezime) VALUES 
('Luka', 'Stojanov'), ('Sofija', 'Nikolova'), ('Filip', 'Petrov'), ('Anja', 'Ristovska'),
('Marko', 'Ivanov'), ('Elena', 'Angelova'), ('Stefan', 'Dimov'), ('Mila', 'Georgieva'),
('Viktor', 'Kolev'), ('Sara', 'Kuzmanova'), ('Andrej', 'Jovanov'), ('Tea', 'Popova'),
('Mateo', 'Iliev'), ('Lana', 'Trajkovska'), ('David', 'Mitrev'), ('Nina', 'Vasileva'),
('Pavel', 'Bogdanov'), ('Iva', 'Dimitrova'), ('Nikola', 'Panev'), ('Maja', 'Simeonova');

UPDATE front_desk 
SET aktiv = (random() > 0.5);

INSERT INTO plata (front_id, iznos) VALUES 
(4, 30000.50), (5, 29500.00), (6, 31000.75), (7, 28000.00),
(8, 32000.25), (9, 27500.00), (10, 30500.60), (11, 29000.00),
(12, 33000.45), (13, 28500.00), (14, 31500.90), (15, 30000.00),
(16, 29800.35), (17, 34000.00), (18, 27000.15), (19, 31000.00),
(20, 28500.55), (21, 32500.00), (22, 29000.80), (23, 30000.00);

SELECT 
    f.id, 
    f.ime, 
    f.prezime, 
    p.iznos::MONEY AS plata_iznos,
    p.isplata_data
FROM front_desk f
JOIN plata p ON f.id = p.front_id
ORDER BY f.id ASC;

CREATE VIEW v_plata_racuneta AS 
	SELECT 
		f.id,
		f.ime || ' ' || f.prezime AS full_ime,
		to_char ( p.iznos ,'FM999,999.00') AS plata,
		f.aktiv  AS status_plata,
		p.isplata_data AS datum 
FROM front_desk f 
JOIN plata p ON f.id = p.front_id;




