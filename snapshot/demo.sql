-- SPDX-FileCopyrightText: 2026 Conduction B.V.
-- SPDX-License-Identifier: EUPL-1.2
--
-- Gives the demo users of the digital policy unit work in Dossiq and puts it on
-- Inês's Today board. Runs once on the snapshot database, after the seeds.

-- Dossiq seeds its cases on admin. Hand the open ones round the unit, so each
-- case handler has cases of their own in My work.
DO $$
DECLARE
    cases text;
BEGIN
    SELECT format('oc_openregister_table_%s_%s', o.register, o.schema) INTO cases
    FROM (
        SELECT (regexp_match(tablename, '^oc_openregister_table_(\d+)_(\d+)$'))[1] AS register,
               (regexp_match(tablename, '^oc_openregister_table_(\d+)_(\d+)$'))[2] AS schema
        FROM pg_tables
    ) o
    JOIN oc_openregister_schemas s ON s.id::text = o.schema
    WHERE s.slug = 'case' AND s.application = 'dossiq';

    IF cases IS NULL THEN
        RAISE EXCEPTION 'Dossiq case table not found';
    END IF;

    EXECUTE format($sql$
        UPDATE %1$I c SET assignee = (ARRAY['ines', 'lukas', 'aoife', 'matteo'])[1 + (n.rank %% 4)]
        FROM (SELECT _id, row_number() OVER (ORDER BY deadline NULLS LAST, _id) - 1 AS rank
              FROM %1$I WHERE assignee = 'admin') n
        WHERE c._id = n._id
    $sql$, cases);
END
$$;

-- Cases and customers on Inês's Today board.
INSERT INTO oc_launchpad_widget_placements (dashboard_id, widget_id, grid_x, grid_y, grid_width, grid_height, custom_title, show_title, sort_order, created_at, updated_at, content)
SELECT d.id, w.widget_id, w.x, w.y, w.w, w.h, w.title, w.show_title, w.sort_order, now(), now(), w.content
FROM oc_launchpad_dashboards d
CROSS JOIN (VALUES
    ('section-heading', 0, 31, 12, 1, NULL, 0, 900, '{"title":"Cases and customers","description":"Dossiq and Pipelinq, on the same OpenRegister"}'),
    ('nc-widget', 0, 32, 8, 7, 'My open cases', 1, 901, '{"widgetId":"dossiq_my_open_work_widget","displayMode":"vertical","showActions":false,"showHeader":false,"title":"My open cases","headerLink":{"label":"Open Dossiq","href":"/apps/dossiq/"}}'),
    ('tile', 8, 32, 2, 3, 'Cases', 1, 902, '{"mode":"app","appId":"dossiq","colour":"primary-deep","colourToken":"--sc-primary-deep","textColour":"white","showCount":true,"icon":"Briefcase"}'),
    ('tile', 10, 32, 2, 3, 'Customers', 1, 903, '{"mode":"app","appId":"pipelinq","colour":"accent-deep","colourToken":"--sc-accent-deep","textColour":"white","showCount":true,"icon":"AccountGroup"}')
) AS w(widget_id, x, y, w, h, title, show_title, sort_order, content)
WHERE d.user_id = 'ines' AND d.name = 'Today' AND d.type = 'user';
