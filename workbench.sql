-- Locate a missing handoff
-- Run each statement separately in a fresh development database.

CREATE TABLE unishop.handoffs (id TEXT PRIMARY KEY, parent TEXT);

INSERT INTO unishop.handoffs VALUES ('Write', 'Edit'), ('Edit', 'Art'), ('Print', NULL), ('Bind', 'Print');

SELECT id, parent
FROM unishop.handoffs
WHERE parent IS NOT NULL
ORDER BY id;

SELECT a.id, a.parent
FROM unishop.handoffs a LEFT
JOIN unishop.handoffs b ON a.parent = b.id
WHERE b.id IS NULL
AND a.parent IS NOT NULL;
