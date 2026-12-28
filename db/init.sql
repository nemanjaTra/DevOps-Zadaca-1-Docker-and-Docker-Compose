-- PostgreSQL ја извршува датотекава само еднаш: кога волуменот е празен.
CREATE TABLE visits (total BIGINT NOT NULL);
INSERT INTO visits (total) VALUES (0);
