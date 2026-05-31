CREATE DATABASE facmult26;
USE facmult26;
CREATE TABLE Club (
    id_club INT PRIMARY KEY AUTO_INCREMENT,
    Nom_club VARCHAR(30),
    Email VARCHAR(30)
);

CREATE TABLE membres_facm (
    id_membre INT PRIMARY KEY AUTO_INCREMENT,
    Nom VARCHAR(30),
    Prenom VARCHAR(30),
    Genre VARCHAR(10),
    Age INT,
    Matricule VARCHAR(50)
);

CREATE TABLE membres_club (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_club INT,
    id_membre INT,
    Poste VARCHAR(30),

    FOREIGN KEY (id_club) REFERENCES Club(id_club)
    ON DELETE CASCADE,

    FOREIGN KEY (id_membre) REFERENCES membres_facm(id_membre)
    ON DELETE CASCADE
);

DELIMITER $$
CREATE TRIGGER trg_gen_matricule
BEFORE INSERT ON membres_facm
FOR EACH ROW
BEGIN
    SET NEW.Matricule = CONCAT('FACM-', DATE_FORMAT(NOW(3),'%i%s%f'),'@ult');
END$$

DELIMITER ;

-- TRIGGERS DE VALIDATION
-- BEFORE INSERT (âge)
DELIMITER $$

CREATE TRIGGER trg_age_insert
BEFORE INSERT ON membres_facm
FOR EACH ROW
BEGIN
    IF NEW.Age < 18 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Age inférieur à 18 interdit';
    END IF;
END$$

DELIMITER ;

-- TRIGGER BEFORE UPDATE (âge + genre)
DELIMITER $$

CREATE TRIGGER trg_update_check
BEFORE UPDATE ON membres_facm
FOR EACH ROW
BEGIN
    IF NEW.Age <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Age invalide';
    END IF;

    IF NEW.Genre NOT IN ('H','F') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Genre invalide';
    END IF;
END$$

DELIMITER ;

-- TRIGGER AFTER UPDATE
DELIMITER $$

CREATE TRIGGER trg_after_update
AFTER UPDATE ON membres_facm
FOR EACH ROW
BEGIN
    SET @msg_update = CONCAT('Membre modifié: ', OLD.Nom);
END$$

DELIMITER ;

-- BEFORE DELETE
DELIMITER $$

CREATE TRIGGER trg_before_delete
BEFORE DELETE ON membres_facm
FOR EACH ROW
BEGIN
    SET @msg_delete = CONCAT('Suppression de ', OLD.Nom);
END$$

DELIMITER ;

-- AFTER DELETE
DELIMITER $$

CREATE TRIGGER trg_after_delete
AFTER DELETE ON membres_facm
FOR EACH ROW
BEGIN
    SET @msg_delete_ok = CONCAT('Suppression réussie: ', OLD.Nom);
END$$

DELIMITER ;

-- PROCEDURE D'INSERTION DES CLUBS

DELIMITER $$
create procedure add_club(
	in pNom_club varchar(30),
    in pEmail varchar(50)
)
begin
	insert into Club(Nom_club,Email)value(pNom_club,pEmail);
end $$
DELIMITER ;
call add_club('Club Informatique','cimult@gmail');
-- PROCEDURE D'INSERTION DES MEMBRES DES CLUBS

DELIMITER $$
create procedure ajouter_membres_club(
	in pId_club int,
    in pId_membre_facm int,
    in pPoste varchar(30)
)
begin
	insert into membres_club(id_club,id_membre,Poste) values(pId_club,pId_membre_facm,pPoste);
end $$
DELIMITER ;

call ajouter_membres_club(1,1,'President');

-- PROCEDURE D'INSERTION DES MEMBRES DE LA FACM
DELIMITER $$
CREATE PROCEDURE inserer_membre(
    IN pNom VARCHAR(30),
    IN pPrenom VARCHAR(30),
    IN pGenre VARCHAR(10),
    IN pAge INT
)
BEGIN
    INSERT INTO membres_facm(Nom,Prenom,Genre,Age)
    VALUES(pNom,pPrenom,pGenre,pAge);
END$$

DELIMITER ;
call inserer_membre('Manariyo','Ernel Guy','H',23);
call inserer_membre('Bahati','Christian','H',25);

-- PROCEDURES D'AFFICHAGE DES MEMBRES DE LA
DELIMITER $$
CREATE PROCEDURE afficher_membres(IN p_id_club INT)
BEGIN
    SELECT m.Nom, m.Prenom, c.Nom_club, mc.Poste, m.Matricule
    FROM membres_facm m
    JOIN membres_club mc ON m.id_membre = mc.id_membre
    JOIN Club c ON c.id_club = mc.id_club
    WHERE c.id_club = p_id_club;
END$$

DELIMITER ;
call afficher_membres(1);

-- PROCEDURE POUR UPDATE DE L'AGE D'UN MEMBRE DE LA FACM
DELIMITER $$

CREATE PROCEDURE modifier_membre(IN pId INT, IN pAge INT)
BEGIN
    UPDATE membres_facm
    SET Age = pAge
    WHERE id_membre = pId;
END$$

DELIMITER ;
call modifier_membre(1,20);

-- PROCEDURE DE SUPPRESSION D'UN MEMBRE DU CLUB
DELIMITER $$

CREATE PROCEDURE supprimer_membre(IN pId INT)
BEGIN
    DELETE FROM membres_club WHERE id_membre = pId;
END$$

DELIMITER ;
call supprimer_membre(1);

-- PROCEDURE DE SUPPRESSION D'UN MEMBRE DE LA FACM
DELIMITER $$

CREATE PROCEDURE supprimer_membre_FACM(IN pId INT)
BEGIN
    DELETE FROM membres_facm WHERE id_membre = pId;
END$$

DELIMITER ;
call supprimer_membre_FACM(1);
select * from membres_club;
