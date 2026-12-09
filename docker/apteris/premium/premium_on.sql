-- Apteris: premium permanente para todas as contas, as atuais e as novas.
-- Pode rodar de novo sem problema.
--   lastday  (Canary e MyAAC): 4102444800 = 2100-01-01 UTC
--   premdays (login-server, que ignora lastday): 20000 dias. Nao aumentar muito:
--            agora + premdays precisa caber em 32 bits.
CREATE TABLE IF NOT EXISTS `apteris_premium_backup` AS
	SELECT `id`, `premdays`, `premdays_purchased`, `lastday` FROM `accounts`;

DROP TRIGGER IF EXISTS `apteris_premium_insert`;
DROP TRIGGER IF EXISTS `apteris_premium_update`;
CREATE TRIGGER `apteris_premium_insert` BEFORE INSERT ON `accounts`
	FOR EACH ROW SET NEW.`lastday` = GREATEST(NEW.`lastday`, 4102444800), NEW.`premdays` = GREATEST(NEW.`premdays`, 20000);
-- O site e o servidor regravam esses campos ao salvar a conta; este trigger nao deixa baixar.
CREATE TRIGGER `apteris_premium_update` BEFORE UPDATE ON `accounts`
	FOR EACH ROW SET NEW.`lastday` = GREATEST(NEW.`lastday`, 4102444800), NEW.`premdays` = GREATEST(NEW.`premdays`, 20000);

UPDATE `accounts` SET `lastday` = 4102444800, `premdays` = 20000;
