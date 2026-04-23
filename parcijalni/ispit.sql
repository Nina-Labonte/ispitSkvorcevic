CREATE DATABASE vijesti_ph;
USE vijesti_ph;

CREATE TABLE kategorija_ph (
    id INT PRIMARY KEY AUTO_INCREMENT,
    naziv VARCHAR(50)
);

CREATE TABLE korisnik_ph (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ime VARCHAR(50),
    aktivan BOOLEAN DEFAULT TRUE
);

CREATE TABLE vijesti_ph (
    id INT PRIMARY KEY AUTO_INCREMENT,
    naslov VARCHAR(100),
    tekst TEXT,
    arhivirana BOOLEAN DEFAULT FALSE,
    kategorija_id INT,
    FOREIGN KEY (kategorija_id) REFERENCES kategorija_ph(id)
);

CREATE TABLE komentar_ph (
    id INT PRIMARY KEY AUTO_INCREMENT,
    tekst TEXT,
    broj_lajkova INT DEFAULT 0,
    broj_dislajkova INT DEFAULT 0,
    uvredljivost ENUM('da', 'ne') DEFAULT 'ne',
    vijesti_id INT,
    korisnik_id INT,
    FOREIGN KEY (vijesti_id) REFERENCES vijesti_ph(id),
    FOREIGN KEY (korisnik_id) REFERENCES korisnik_ph(id)
);



INSERT INTO kategorija_ph (naziv) VALUES 
('Znanost'), 
('Ekologija'), 
('Cudne vijesti');

INSERT INTO korisnik_ph (ime, aktivan) VALUES 
('Marko', true), 
('Ana', false),
('Luka', true), 
('Maja', true), 
('Iva', true),
('Davor', true);

INSERT INTO vijesti_ph (naslov, tekst, kategorija_id) VALUES 
('Ozonski omotac se regenerira', 'Znanstvenici su otkrili da se rupa smanjuje...', 2),
('Britanija izumila pametnu ribu', 'Robot-riba koja skuplja mikroplastiku...', 1),
('Beba u zraku', 'Putnica je rodila tijekom leta iz Jamajke za New York, a budući da je beba rođena u zraku, njezino državljanstvo još nije poznato.', 3);



INSERT INTO komentar_ph (tekst, broj_lajkova, broj_dislajkova, uvredljivost, vijesti_id, korisnik_id) VALUES 
('JEEJ!', 10, 2, 'ne', 1, 1),
('Sjajne vijesti za planet!', 25, 1, 'ne', 1, 3),
('Roboti su budućnost ekologije.', 12, 0, 'ne', 2, 4),
('Ovo je stvarno nevjerojatno, sretno bebi!', 50, 2, 'ne', 3, 5),
('Zanima me koje će državljanstvo dobiti na kraju?', 30, 0, 'ne', 3, 6),
('Nadam se da su majka i beba dobro.', 15, 1, 'ne', 3, 3),
('Skeptičan sam oko ovog robota...', 2, 8, 'ne', 2, 5);


CREATE OR REPLACE VIEW pogled_komentari_ph AS
SELECT kor.ime, COUNT(kom.id) AS ukupno_komentara
FROM korisnik_ph kor
LEFT JOIN komentar_ph kom ON kor.id = kom.korisnik_id
GROUP BY kor.id;


DELIMITER //
CREATE TRIGGER zabrani_neaktivne_ph
BEFORE INSERT ON komentar_ph
FOR EACH ROW
BEGIN
    DECLARE v_aktivan BOOLEAN;
    SELECT aktivan INTO v_aktivan FROM korisnik_ph WHERE id = NEW.korisnik_id;
    IF v_aktivan = FALSE THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Greška: neaktivan korisnik nemoze ostavit komentar!';
    END IF;
END; //
DELIMITER ;


DELIMITER //
CREATE PROCEDURE top_pristojni_korisnici_ph()
BEGIN
    SELECT kor.ime, COUNT(kom.id) as broj_dobrih_komentara
    FROM korisnik_ph kor
    JOIN komentar_ph kom ON kor.id = kom.korisnik_id
    WHERE kom.uvredljivost = 'ne' 
    GROUP BY kor.id
    ORDER BY broj_dobrih_komentara DESC 
    LIMIT 5; 
END; //
DELIMITER ;


DELIMITER //
CREATE PROCEDURE vijesti_iz_kategorije_ph(IN kat_naziv VARCHAR(50))
BEGIN
    SELECT v.naslov, COUNT(kom.id) as broj_komentara
    FROM vijesti_ph v
    JOIN kategorija_ph kat ON v.kategorija_id = kat.id
    LEFT JOIN komentar_ph kom ON v.id = kom.vijesti_id
    WHERE kat.naziv = kat_naziv
    GROUP BY v.id;
END; //
DELIMITER ;


CALL vijesti_iz_kategorije_ph('Cudne vijesti');


SELECT v.naslov 
FROM vijesti_ph v
JOIN komentar_ph k ON v.id = k.vijesti_id
WHERE k.broj_lajkova > k.broj_dislajkova;

