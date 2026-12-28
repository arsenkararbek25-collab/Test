--// SystemDLS | LocalScript/executor | RightShift или точка справа сверху = меню | Hooks.Имя = function(enabled, values) end
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local U, UO, US, V2, RGB = UDim2.new, UDim2.fromOffset, UDim2.fromScale, Vector2.new, Color3.fromRGB
local AY, AX, TL, TC, TR, FH, HC = Enum.AutomaticSize.Y, Enum.AutomaticSize.X, Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center
local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")
local NAME = "SystemDLS"
-- ключ -> "rbxassetid://ID". пусто = точка.
local ICONS = {
logo = "rbxassetid://136537582572967",
settings = "rbxassetid://131063614268548",
configs = "rbxassetid://17497030196",
search = "rbxassetid://18195291644",
waypoints = "rbxassetid://137437701345525",
ring = "rbxassetid://133627282918101",
-- логотип/верх:  logo, sidebar, star, lang, theme, collapse, close
-- сайдбар:       all, combat, movement, player, render, visual, client, configs, friends, waypoints, settings, search
-- модули:        module, keybind, favorite
-- настройки:     slider, check, drop, bind, color, refresh, pencil, chevron, plus, button
-- худ:           hud, cooldowns, potions, keybinds, staff, tracker, info, item
}
local Hooks = {}
local function hex(h)
h = h:gsub("#", "")
return RGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
end
local C = {
bg = RGB(11, 11, 12),
side = RGB(13, 13, 14),
card = RGB(15, 15, 16),
field = RGB(11, 11, 12),
stroke = RGB(33, 33, 36),
line = RGB(27, 27, 30),
text = RGB(232, 232, 234),
sub = RGB(104, 104, 110),
dim = RGB(70, 70, 76),
on = RGB(228, 228, 230),
off = RGB(50, 50, 54),
sel = RGB(27, 27, 30),
hover = RGB(21, 21, 23),
chip = RGB(30, 30, 33),
hud = RGB(7, 7, 8),
cross = RGB(255, 120, 40),
}
local F = Enum.Font.GothamMedium
local FB = Enum.Font.GothamBold
local function mk(class, props, parent)
local o = Instance.new(class)
if o:IsA("GuiObject") then o.BorderSizePixel = 0 o.AutoLocalize = false end
if class == "TextButton" then o.AutoButtonColor = false o.Text = "" end
for k, v in pairs(props) do o[k] = v end
o.Parent = parent
return o
end
local function round(o, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, col, t)
return mk("UIStroke", { Color = col or C.stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function pad(o, l, t, r, b)
return mk("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) }, o)
end
local function list(o, gap, dir, ha)
return mk("UIListLayout", {
Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder,
FillDirection = dir or Enum.FillDirection.Vertical, HorizontalAlignment = ha or Enum.HorizontalAlignment.Left,
}, o)
end
local function txt(parent, t, size, col, font, pos, sz, align)
return mk("TextLabel", {
BackgroundTransparency = 1, Text = t, TextSize = size, TextColor3 = col, Font = font or F,
Position = pos or U(), Size = sz or U(1, 0, 1, 0),
TextXAlignment = align or TL, TextTruncate = Enum.TextTruncate.AtEnd,
}, parent)
end
local function tween(o, props, t)
TS:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function hover(b, normal, over)
b.MouseEnter:Connect(function() tween(b, { BackgroundColor3 = over }, 0.1) end)
b.MouseLeave:Connect(function() tween(b, { BackgroundColor3 = normal }, 0.1) end)
end
-- точка либо декал. pos — левый-центр.
local function icon(key, parent, pos, size, col)
size = size or 5
local id = ICONS[key]
if id and id ~= "" then
return mk("ImageLabel", {
BackgroundTransparency = 1, Image = id, ImageColor3 = col or C.sub,
AnchorPoint = V2(0, 0.5), Position = pos, Size = UO(size + 7, size + 7),
}, parent)
end
local d = mk("Frame", {
BackgroundColor3 = col or C.sub,
AnchorPoint = V2(0, 0.5), Position = pos + UO(3, 0), Size = UO(size, size),
}, parent)
round(d, size)
return d
end
local function tint(ic, col)
if ic:IsA("ImageLabel") then ic.ImageColor3 = col else ic.BackgroundColor3 = col end
end
local KC = Enum.KeyCode
local function bindText(k)
if not k then return "None" end
local s = k.Name:gsub("Right", "R"):gsub("Left", "L")
return s:upper()
end
local function sl(name, desc, min, max, def, dec, suf) return { t = "slider", name = name, desc = desc, min = min, max = max, def = def, dec = dec or 0, suf = suf or "" } end
local function dd(name, desc, opts, def) return { t = "drop", name = name, desc = desc, opts = opts, def = def or opts[1] } end
local function ck(name, desc, def) return { t = "check", name = name, desc = desc, def = def or false } end
local function bd(name, desc, def) return { t = "bind", name = name, desc = desc, def = def } end
local function co(name, desc, def) return { t = "color", name = name, desc = desc, def = def or "#FFFFFF" } end
local function sg(name, opts, def) return { t = "seg", name = name, opts = opts, def = def or opts[1] } end
local function bt(label, desc) return { t = "button", name = label, desc = desc } end
local function ls(items) return { t = "list", items = items, name = "list" } end
local modules = {}
local function newModule(cat, name, bind, enabled, settings, col)
local m = { cat = cat, name = name, bind = bind, enabled = enabled, settings = settings or {}, values = {}, col = col }
for _, s in ipairs(m.settings) do
if s.def ~= nil then m.values[s.name] = s.def end
end
return m
end
local function M(cat, name, bind, enabled, settings, col)
local m = newModule(cat, name, bind, enabled, settings, col)
table.insert(modules, m)
return m
end
---- Client
local hudModule = M("Client", "HudModule", nil, true, {
dd("Элементы", "Что показывать в HUD", { "Ватермарка", "Кулдауны", "Зелья", "Кейбинды", "Стафф", "Вейпоинты", "Координаты", "Трекер" }),
bt("Сбросить позиции HUD"),
})
M("Client", "SoundsModule", nil, true, { sl("Громкость", "Общая громкость звуков", 0, 100, 20, 0, "%") })
M("Client", "MSF", nil, false, { bd("Кнопка", "Кнопка для включения мыши на другой", KC.F) })
local sysGui = M("Client", "SystemGui", KC.RightShift, false)
M("Client", "PanicModule", nil, false)
M("Client", "CleanHud", nil, true)
M("Client", "RPSpoofer", nil, false)
local themeModule = M("Client", "ThemeModule", nil, true, {
ck("Кроме GUI", "Не применять настроенный стиль рендера к GUI (только к HUD в его настройках)", true),
sg("Режим отображения", { "Обычный", "Прозрачный" }),
sl("Размер GUI", "Общий масштаб меню клиента", 0.6, 1.4, 1, 2, "x"),
ck("Гуи блюр", "Размывать фон за открытым интерфейсом", true),
co("Свой акцент", "Акцентный цвет клиента", "#FFFFFF"),
})
M("Client", "Waypoints", nil, true, {
ck("Рендер в мире", "Отображать плашку вейпоинта в мире", true),
ck("Рендер в худе", "Показывать вейпоинты в HUD-списке", true),
sl("Макс. дистанция", "Максимальная дистанция отображения", 100, 5000, 1000, 0, "м"),
sl("Размер плашки", "Размер плашки вейпоинта в мире", 10, 100, 50, 0, "%"),
ck("Тоггл скрывает в мире", "Чекбокс на карточке прячет плашку в мире", true),
ck("Авто-удаление смерти", "Удалять точку смерти при возрождении"),
})
M("Client", "StreamBypass", nil, false, {
ck("Худ", "Прячет наш худ элементы", true), ck("Гуи", "Прячет меню клиента", true),
ck("Оверлеи", "Прячет оверлеи модулей", true), ck("Плашки в мире", "Прячет плашки в мире", true),
})
M("Client", "SoundPack", nil, false, { dd("Пак", "Набор звуков интерфейса", { "Мягкий", "Резкий", "Тихий" }) })
---- Combat
M("Combat", "AimAssist", KC.V, true, {
dd("Ротация", "Режим ротации прицеливания", { "Легит", "Жёсткая", "Плавная" }),
sl("Сглаживание", "Чем выше, тем плавнее доводится прицел", 0, 5, 1, 2),
sl("Макс. лерп", "Верхний предел доли угла, проходимой за тик", 0, 3, 1.5, 2),
sl("Мин. лерп", "Нижний предел доли угла, проходимой за тик", 0, 1, 0.05, 2),
ck("Рандомизация", "Добавлять фазовые случайные колебания скорости", true),
dd("Приоритет", "По какому параметру выбирать цель", { "Угол", "Дистанция", "Здоровье" }),
sl("Дистанция", "Максимальная дистанция до цели", 1, 8, 4.5, 1),
sl("Фов", "Угол обзора для захвата цели", 10, 360, 360, 0),
}, 1)
M("Combat", "TriggerBot", KC.R, true, {
dd("Режим", "Режим атаки", { "Смарт", "Всегда", "По кулдауну" }),
dd("Цели", "Тип целей для атаки", { "Все", "Игроки", "Мобы" }),
dd("Бить", "Условия для атаки", { "Только с оружием", "Всегда" }),
sl("Дистанция", "Максимальная дальность удара", 1, 6, 2.9, 1),
ck("Через энтити", "Бить цель сквозь любые живые сущности"),
ck("Свой кулдаун", "Игнорировать ванильный кулдаун и бить с custom процентом готовности"),
ck("ТПС синк", "Подгонять тайминг ударов под ТПС сервера"),
ck("Не бить свапов", "Пропускать последние тики падения — сервер засчитывает такой удар"),
}, 2)
M("Combat", "Hitbox", nil, false, {
dd("Цели", "Какие сущности увеличивать", { "Игроки", "Мобы", "Все" }),
ck("Только с оружием", "Работает только при оружии в руке", true),
ck("Только в броне", "Работает только на игроках в броне"),
ck("Фиксированный размер", "Использовать фиксированный размер хитбокса", true),
sl("Фикс. размер", "Фиксированный размер хитбокса", 0.1, 2, 0.7, 2),
ck("Только на противнике", "Увеличивать хитбокс только для последней атакованной цели"),
ck("Невидимый хитбокс", "Не показывать увеличенный хитбокс"),
ck("Скрыть индикатор", "Скрыть индикатор атаки на увеличенном хитбоксе", true),
dd("Режим ротации", "Тип ротации обхода", { "Обычный", "Жёсткий" }),
}, 3)
M("Combat", "AutoCrystal", KC.B, true, {
sl("Дистанция", "Дистанция до кристалла", 1, 8, 4.5, 1),
sl("Задержка", "Задержка между действиями", 0, 500, 50, 0, "мс"),
sl("Скорость наводки", "Скорость поворота камеры", 1, 20, 5, 1),
ck("Ротация", "Поворачивать камеру к кристаллу", true),
ck("Только на земле", "Работает только если игрок на земле"),
}, 1)
M("Combat", "AutoAnchor", nil, false, {
ck("Авто при ставке", "Автоматически заряжать и взрывать при ручной ставке якоря", true),
dd("Тип задержки", "Тип задержки между действиями", { "Тиковая", "Миллисекундная" }),
sl("Делей ставки", "Задержка после постановки якоря", 0, 20, 1, 0),
sl("Скорость наводки", "Скорость поворота камеры", 1, 20, 5, 1),
ck("Свапать обратно", "Вернуть предмет в руку после взрыва", true),
ck("Ротация", "Поворачивать камеру к якорю", true),
bd("Клавиша якоря", "Кнопка для начала цепочки"),
}, 2)
M("Combat", "AutoStart", nil, false, {
dd("Режим", "Порядок действий: сначала ставить ТНТ или сначала стрелять", { "Сначала ставить", "Сначала стрелять" }),
bd("Бинд активации", "Кнопка для активации AutoCart", KC.V),
sl("Тики зарядки лука", "Сколько тиков заряжать лук", 1, 20, 7, 0),
sl("Делей установки", "Задержка между действиями (тики)", 0, 20, 2, 0),
sl("Скорость наводки", "Скорость поворота камеры", 1, 20, 5, 1),
ck("Авто-выкл", "Выключить модуль после выстрела"),
}, 3)
M("Combat", "MaceSwap", nil, false, nil, 1)
M("Combat", "AntiBot", nil, false, { ck("Удалять из мира", "Полностью скрывает обнаруженных ботов.") }, 1)
M("Combat", "ShieldTap", nil, false, { ck("В воздухе", "W-тап в воздухе") }, 1)
M("Combat", "TapMouse", nil, false, {
sl("Кулдаун", "Тиков между ударами", 0, 40, 15, 0),
ck("Пауза в экране", "Останавливать удары когда открыт экран", true),
}, 1)
M("Combat", "ShiftTap", nil, false, nil, 2)
---- Movement
M("Movement", "InvMove", nil, false, {
ck("Бегать в инвентаре", "Позволяет двигаться с открытым инвентарём", true),
ck("Бегать в гуи", "Позволяет двигаться с открытым гуи клиента", true),
}, 1)
M("Movement", "ElytraSwap", nil, false, {
bd("Клавиша свапа", "Кнопка для смены элитры", KC.G),
bd("Клавиша фейерверка", "Кнопка для запуска фейерверка", KC.F),
ck("Открывать инвентарь", "Открывать инвентарь при свапе"),
}, 2)
M("Movement", "FreeCam", nil, false, {
sl("Скорость", "Скорость движения камеры", 0.1, 5, 0.5, 2),
sl("Анимация возврата", "Длительность плавного возврата камеры к игроку в мс (0 — мгновенно)", 0, 1000, 300, 0, "мс"),
ck("Отключать при уроне", "Автоматически отключать при получении урона", true),
co("Цвет подсветки", "Цвет бокса, показывающего положение игрока", "#00FF66"),
}, 3)
M("Movement", "NoJumpDelay", nil, false, nil, 1)
M("Movement", "Sprint", nil, false, nil, 2)
M("Movement", "Speed", nil, false, {
sl("Дистанция", "Дистанция до цели", 0, 6, 2.5, 1),
sl("Скорость", "Скорость перемещения", 0, 6, 3, 1),
sl("Расширение", "Расширение хитбокса", 0, 2, 0.5, 1),
ck("Только игроки", "Атаковать только игроков, не мобов", true),
ck("Требуется движение", "Работает только когда игрок двигается", true),
}, 3)
M("Movement", "JumpReset", nil, false, {
ck("Шанс", "Включить случайный шанс прыжка", true),
sl("Процент", "Вероятность прыжка", 0, 100, 80, 1),
}, 1)
M("Movement", "NoWeb", nil, false, { sl("Скорость", "Скорость перемещения", 0, 2, 0.6, 1) }, 2)
M("Movement", "LagRange", nil, false, {
sl("Задержка", "Заморозка пакетов (мс, рандом 0..2x)", 0, 1000, 300, 0, "мс"),
sl("Дистанция", "Дистанция до ближайшего игрока для активации", 1, 30, 10, 1, "м"),
ck("Показать серверную позицию", "Отображает вашу модельку на сервере"),
}, 3)
M("Movement", "BoatFly", nil, false, {
sl("Скорость вверх", "Скорость вертикального полёта вверх", 0, 2, 0.4, 2),
sl("Скорость вниз", "Скорость вертикального полёта вниз", 0, 2, 0.4, 2),
sl("Скорость в стороны", "Горизонтальная скорость полёта лодки", 0, 2, 0.6, 2),
sl("Скорость в блоках", "Скорость движения сквозь блоки", 0, 2, 0.25, 2),
sl("Дистанция проверки", "Дистанция обнаружения блоков впереди лодки", 0, 5, 0.5, 1),
ck("Использование предметов", "Позволяет использовать предметы в лодке"),
}, 1)
M("Movement", "FakeLag", nil, false, {
sl("Задержка", "Заморозка пакетов (мс, рандом 0..2x)", 0, 1000, 300, 0, "мс"),
ck("Показать серверную позицию", "Отображает вашу модельку на сервере", true),
dd("Режим отображения", "Модель или бокс", { "Модель", "Бокс" }),
}, 2)
M("Movement", "Blink", nil, false, { ck("Показать серверную позицию", "Отображает вашу модельку на сервере", true) }, 2)
M("Movement", "NoSlow", nil, false, {
ck("Только на земле", "Убирает замедление только если игрок на земле."),
ck("Только арбалет", "Работает только при использовании арбалета."),
}, 2)
---- Player
M("Player", "RPSpoofer", nil, false, nil, 1)
M("Player", "FastUse", nil, false, {
sl("Задержка", "Задержка между использованиями (тики)", 0, 10, 0, 0),
ck("Только опыт", "Работает только с пузырьками опыта"),
}, 1)
M("Player", "NoArmorStand", nil, false, nil, 1)
M("Player", "SwapWheel", nil, false, {
bd("Клавиша колеса", "Удерживай — открывается колесо свапа, отпусти над сегментом для действия."),
bt("Настроить колесо", "Ячейки: открыть редактор колеса свапа"),
sl("Кол-во ячеек", "Сколько сегментов в колесе", 2, 12, 6, 0),
}, 1)
M("Player", "AirStuck", KC.G, false, {
ck("Отменить движение", "Блокирует ввод движения игрока", true),
ck("Бесшумная заморозка", "Подменяет позицию в исходящих пакетах на замороженную", true),
}, 2)
M("Player", "AutoRespawn", nil, false, { ck("Показывать координаты смерти", "Отображать координаты смерти", true) }, 2)
M("Player", "AutoSwap", nil, false, {
dd("Сервер", "Выбор набора биндов под конкретный сервер", { "ФТ", "РВ", "СТ" }),
dd("Режим", "Режим свапа", { "None", "Тотем", "Шар", "Меч" }),
bd("Бинд свапа", "Кнопка для свапа в offhand"),
}, 2)
M("Player", "NoPush", nil, false, nil, 3)
M("Player", "AutoHealthPot", nil, false, {
sl("Скорость наводки", "Скорость поворота камеры", 1, 30, 15, 1),
bd("Кнопка зелья здоровья", "Кнопка для использования лечебного зелья", KC.H),
}, 3)
M("Player", "AutoTool", nil, false, { ck("Не ломать инструмент", "Не использовать сломанные инструменты", true) }, 3)
M("Player", "AutoLeave", nil, false, {
sl("Дистанция", "Минимальная дистанция до игрока для срабатывания", 1, 50, 10, 0, " блоков"),
ck("Кристаллы", "Учитывать кристаллы рядом"),
}, 3)
---- Render
local itemList = {
{ "Взрывная трапка", "#26FF87" }, { "Заряд вихря", "#26FFDB" }, { "Божья аура", "#26FFFF" }, { "Арбалет", "#26DBFF" },
{ "Шалкер", "#2687FF" }, { "Хлопушка", "#2693FF" }, { "Святая вода", "#2666FF" }, { "Зелье Гнева", "#2643FF" },
{ "Зелье Палладина", "#2926FF" }, { "Зелье Ассасина", "#4426FF" }, { "Зелье Радиации", "#6226FF" }, { "Снотворное", "#9326FF" },
{ "Талисман Мрака", "#B726FF" }, { "Талисман Вихря", "#DB26FF" }, { "Талисман Демона", "#FF26FF" }, { "Талисман Раздора", "#FF26DB" },
{ "Талисман Ярости", "#FF2687" }, { "Талисман Крушителя", "#FF2693" }, { "Талисман Карателя", "#FF2666" }, { "Талисман Тирана", "#FF264A" },
}
M("Render", "AuctionHelper", nil, false, {
dd("Подсветка", "Способ отрисовки подсветки", { "Мигать", "Статично", "Контур" }),
ck("Цена за 1 предмет", "Показывать цену за 1 штуку в слотах с количеством > 1"),
ck("Только хилки + рега", "Среди питьевых зелий исцеления подсвечивать только связку Исцеление II + Регенерация"),
ck("Только сила + скорость", "Среди питьевых зелий силы подсвечивать только связку Сила III + Скорость III"),
ck("Только кирка с Бульдозером", "Подсвечивать только кирки с Бульдозером и Эффективностью V+"),
ck("Только булава с чарами", "Подсвечивать только булавы с Остротой VII и Пробитием III"),
co("Дешевый предмет", "Цвет подсветки для предмета с наименьшей общей ценой", "#4BFF4B"),
co("Выгодный предмет", "Цвет подсветки выгодного предмета", "#4B7BFF"),
ls(itemList),
}, 1)
M("Render", "NameTags", nil, false, {
dd("Обход HP", "Режим получения реального HP", { "FT", "RW", "Off" }),
dd("Режим HP", "Способ отображения здоровья", { "Очки здоровья", "Полоска", "Числа" }),
sl("Размер", "Масштаб имени игрока", 0.1, 1, 0.35, 2),
ck("Фон плашки", "Рисовать подложку за неймтегом. Выключено — только текст и иконки.", true),
sl("Прозрачность плашки", "Непрозрачность фона за ником", 0, 100, 100, 0, "%"),
sl("Дистанция", "Максимальная дистанция рендера", 10, 200, 64, 0, " блоков"),
dd("Цели", "Кого отображать", { "Друзья", "Все", "Враги" }),
dd("Что рендерить", "Какие элементы отображать на неймтеге", { "Всё", "Ник", "HP" }),
}, 2)
M("Render", "ChunkAnimator", nil, false, {
dd("Режим", "Откуда выезжают чанки (Гибрид — ниже горизонта снизу, выше — сверху)", { "Снизу", "Сверху", "Гибрид" }),
sl("Длительность", "Время анимации одной секции", 100, 3000, 1000, 0, "мс"),
dd("Изинг", "Функция сглаживания анимации", { "Дуга", "Линейный", "Плавный" }),
}, 3)
M("Render", "PlayerESP", nil, false, {
dd("Цели", "На кого работает ЕСП", { "Игроки", "Мобы", "Все" }),
dd("Режим", "Режим отображения", { "Бокс", "Контур", "Плашка" }),
ck("Показывать друзей", "Отображать друзей"),
}, 3)
---- Visual
M("Visual", "NoRender", nil, true, { dd("Отключить", "Что отключить", { "Огонь в худе", "Туман", "Тряска", "Частицы" }) }, 1)
M("Visual", "Enhancer", nil, false, {
dd("Чат", "Настройки чата", { "Бесконечный чат", "Обычный" }),
dd("Таб", "Настройки списка игроков", { "Подсвечивать друга", "Обычный" }),
ck("Чистый F3", "Скрывает дефолтный экран отладки и рисует компактный оверлей при открытом F3."),
ck("Анимация ввода", "Анимация печати при вводе сообщения"),
}, 2)
M("Visual", "CameraChecks", nil, false, {
sl("Дистанция камеры", "Максимальное отдаление камеры от персонажа", 1, 12, 4, 1),
ck("Сквозь стены", "Позволяет камере проходить сквозь стены"),
sl("Анимация F5", "Длительность плавного перехода камеры в мс (0 — мгновенно)", 0, 1000, 250, 0, "мс"),
}, 3)
M("Visual", "CustomTime", nil, false, { sl("Время суток", "0 — рассвет, 6000 — полдень, 12000 — закат, 18000 — полночь", 0, 24000, 6000, 0) }, 1)
M("Visual", "MotionBlur", nil, false, {
sl("Сила", "Интенсивность смазки кадра", 0, 3, 1, 2, "x"),
sl("Сэмплы", "Плотность выборки пикселей: выше — плавнее, но дороже", 4, 64, 32, 0),
}, 2)
M("Visual", "Saturation", nil, true, {
sl("Насыщенность", "0 — серый, 1 — обычный, выше — насыщеннее", 0, 2, 2, 2),
ck("Только мир", "Применять только к миру. Руки и HUD останутся обычными"),
}, 3)
M("Visual", "Bloom", nil, false, {
sl("Порог", "Минимальная яркость пикселя для попадания в bloom", 0, 1, 0.9, 2),
sl("Интенсивность", "Яркость свечения", 0, 8, 4, 2),
sl("Сила свечения", "Множитель радиуса свечения", 0, 6, 3, 2, "x"),
}, 1)
M("Visual", "NoFog", nil, false, { ck("Не трогать под водой", "Оставлять ванильный туман под водой/лавой", true) }, 2)
M("Visual", "HitboxChecks", nil, false, { ck("Сквозь стены", "Показывать хитбоксы сквозь стены") }, 3)
M("Visual", "Zoom", nil, false, nil, 1)
M("Visual", "FrameSync", nil, false, nil, 3)
M("Visual", "AttackEffects", nil, false, {
dd("Эффект", "Что вспыхивает в точке удара", { "Плазма", "Искры", "Кольцо" }),
sl("Радиус", "Размер эффекта в блоках", 0.1, 4, 1.4, 2),
sl("Температура", "Плотность эффекта: ядро, толщина лучей и волн", 0, 3, 1, 2),
sl("Яркость", "Интенсивность свечения", 0, 2, 0.8, 2),
sl("Насыщенность", "1 — цвет как есть, выше — чище и сочнее", 0, 2, 1.2, 2),
sl("Длительность", "Время жизни эффекта", 50, 1500, 480, 0, " мс"),
ck("Цвет темы", "Красить вспышку в акцентный цвет темы клиента", true),
}, 1)
M("Visual", "TargetESP", nil, false, {
dd("Эффект", "Форма метки цели", { "Кольцо", "Круг", "Призрак" }),
co("Цвет", "Цвет метки", "#EF4444"),
sl("Скорость", "Скорость анимации", 0.1, 3, 0.7, 1),
sl("Длительность", "Сколько метка держится после удара до затухания", 0.5, 6, 2.3, 1, " с"),
sl("Жирность", "Размер glow-точек", 0.05, 0.5, 0.17, 2),
sl("Радиус", "Радиус метки относительно ширины цели", 0.2, 2, 0.7, 2),
sl("Плотность", "Количество точек метки", 20, 400, 220, 0),
}, 2)
M("Visual", "JumpCircles", nil, false, {
dd("Режим", "Что показывать при прыжке", { "Обычный", "Волна" }),
sl("Длительность", "Время жизни кольца", 100, 3000, 800, 0, " мс"),
sl("Радиус", "Размер кольца в блоках", 0.5, 4, 1.5, 1),
co("Цвет", "Цвет колец и волны", "#7765FF"),
}, 3)
M("Visual", "CrystalChecks", nil, false, {
ck("Менять размер", "Изменять размер и положение кристалла", true),
sl("Размер", "Размер кристалла", 0.5, 4, 2, 2),
}, 3)
local CAT_ORDER = { "Client", "Combat", "Movement", "Player", "Render", "Visual" }
local CATS = {
{ "All", "all" }, { "Combat", "combat" }, { "Movement", "movement" }, { "Player", "player" },
{ "Render", "render" }, { "Visual", "visual" }, { "Client", "client" },
}
local PAGES = { { "Configs", "configs" }, { "Friends", "friends" }, { "Waypoints", "waypoints" } }
-- служебные карточки страниц
local settingsMod = newModule("_", "Интерфейс", nil, true, {
dd("Язык", "Язык интерфейса клиента", { "Русский", "English" }),
ck("Анимации", "Плавное открытие и закрытие меню", true),
bd("Клавиша меню", "Кнопка открытия меню", KC.RightShift),
})
settingsMod.noToggle = true
local function pageCard(label)
local m = newModule("_", label, nil, true, { bt(label) })
m.noHeader = true
return m
end
for _, n in ipairs({ NAME, NAME .. "_HUD" }) do
local old = pg:FindFirstChild(n)
if old then old:Destroy() end
end
local gui = mk("ScreenGui", { Name = NAME, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, pg)
local hud = mk("ScreenGui", { Name = NAME .. "_HUD", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, pg)
local blur = Lighting:FindFirstChild(NAME .. "Blur") or mk("BlurEffect", { Name = NAME .. "Blur", Size = 0 }, Lighting)
local refreshHud = function() end
local resetHud = function() end
local notify = function() end
local setMenu, renderPage, openPalette
local listening
local menuOpen = false
local guiScale = 1
local win = mk("CanvasGroup", {
Name = "Window", BackgroundColor3 = C.bg, AnchorPoint = V2(0.5, 0.5),
Position = US(0.5, 0.5), Size = UO(790, 467), Visible = false, GroupTransparency = 1,
}, gui)
round(win, 11); stroke(win, C.stroke)
local uiScale = mk("UIScale", {}, win)
local function fitScale()
local v = workspace.CurrentCamera.ViewportSize
uiScale.Scale = math.min(1, v.X / 830, v.Y / 510) * guiScale
end
fitScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
local SIDE_W = 152
local TOP_H = 38
-- sidebar
local side = mk("Frame", { BackgroundColor3 = C.side, Size = U(0, SIDE_W, 1, 0), ClipsDescendants = true }, win)
mk("Frame", { BackgroundColor3 = C.line, AnchorPoint = V2(1, 0), Position = U(1, 0, 0, 0), Size = U(0, 1, 1, 0) }, side)
local sideIn = mk("Frame", { BackgroundTransparency = 1, Size = U(0, SIDE_W, 1, 0) }, side)
local logo = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, TOP_H) }, sideIn)
icon("logo", logo, U(0, 14, 0.5, 0), 8, C.text)
txt(logo, NAME, 12, C.text, FB, U(0, 36, 0, 0), U(1, -44, 1, 0))
local navBtns = {}
local function navButton(parent, label, key, y)
local b = mk("TextButton", { BackgroundColor3 = C.sel, BackgroundTransparency = 1,
Position = U(0, 8, 0, y), Size = U(1, -16, 0, 24),
}, parent)
round(b, 7)
local ic = icon(key, b, U(0, 9, 0.5, 0), 6, C.sub)
local tl = txt(b, label, 12, C.sub, F, U(0, 31, 0, 0), U(1, -34, 1, 0))
navBtns[label] = { b = b, tl = tl, ic = ic }
b.MouseEnter:Connect(function() if not navBtns[label].sel then b.BackgroundTransparency = 0.6 end end)
b.MouseLeave:Connect(function() if not navBtns[label].sel then b.BackgroundTransparency = 1 end end)
return b
end
txt(sideIn, "Client categories", 10, C.dim, F, U(0, 16, 0, 44), U(1, -20, 0, 14))
for i, c in ipairs(CATS) do
local b = navButton(sideIn, c[1], c[2], 62 + (i - 1) * 25)
b.MouseButton1Click:Connect(function() renderPage(c[1]) end)
end
local y2 = 62 + #CATS * 25 + 8
txt(sideIn, "Settings", 10, C.dim, F, U(0, 16, 0, y2), U(1, -20, 0, 14))
for i, p in ipairs(PAGES) do
local b = navButton(sideIn, p[1], p[2], y2 + 16 + (i - 1) * 25)
b.MouseButton1Click:Connect(function() renderPage(p[1]) end)
end
local bottom = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0, 108) }, sideIn)
local setBtn = navButton(bottom, "Settings", "settings", 0)
setBtn.MouseButton1Click:Connect(function() renderPage("Settings") end)
local searchBtn = navButton(bottom, "Search", "search", 25)
searchBtn.MouseButton1Click:Connect(function() openPalette() end)
mk("Frame", { BackgroundColor3 = C.line, Position = U(0, 0, 0, 56), Size = U(1, 0, 0, 1) }, bottom)
local user = mk("Frame", { BackgroundTransparency = 1, Position = U(0, 0, 0, 58), Size = U(1, 0, 0, 50) }, bottom)
local av = mk("Frame", { BackgroundColor3 = C.sel, Position = U(0, 12, 0.5, -10), Size = UO(20, 20) }, user)
round(av, 6); stroke(av)
txt(av, lp.DisplayName:sub(1, 1):upper(), 11, C.text, FB, nil, nil, TC)
txt(user, NAME, 11, C.text, FB, U(0, 40, 0.5, -12), U(1, -46, 0, 13))
txt(user, "Singleplayer", 10, C.sub, F, U(0, 40, 0.5, 1), U(1, -46, 0, 12))
-- topbar
local top = mk("Frame", { BackgroundTransparency = 1, Position = U(0, SIDE_W, 0, 0), Size = U(1, -SIDE_W, 0, TOP_H) }, win)
mk("Frame", { BackgroundColor3 = C.line, AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0, 1) }, top)
local sideOpen = true
local scroll -- forward
local function setSide(v)
sideOpen = v
local w = v and SIDE_W or 0
tween(side, { Size = U(0, w, 1, 0) }, 0.18)
tween(top, { Position = U(0, w, 0, 0), Size = U(1, -w, 0, TOP_H) }, 0.18)
tween(scroll, { Position = U(0, w, 0, TOP_H), Size = U(1, -w, 1, -TOP_H) }, 0.18)
end
local function topButton(key, pos, anchor, cb)
local b = mk("TextButton", { BackgroundColor3 = C.sel, BackgroundTransparency = 1, AnchorPoint = anchor, Position = pos, Size = UO(24, 24) }, top)
round(b, 6)
local ic = icon(key, b, U(0.5, -(ICONS[key] and ICONS[key] ~= "" and 6 or 6), 0.5, 0), 6, C.sub)
b.MouseEnter:Connect(function() tween(b, { BackgroundTransparency = 0.5 }, 0.1); tint(ic, C.text) end)
b.MouseLeave:Connect(function() tween(b, { BackgroundTransparency = 1 }, 0.1); tint(ic, C.sub) end)
if cb then b.MouseButton1Click:Connect(cb) end
return b
end
topButton("sidebar", U(0, 8, 0.5, 0), V2(0, 0.5), function() setSide(not sideOpen) end)
mk("Frame", { BackgroundColor3 = C.stroke, Position = U(0, 40, 0.5, -7), Size = U(0, 1, 0, 14) }, top)
local pageTitle = txt(top, "All", 12, C.text, F, U(0, 52, 0, 0), U(0, 200, 1, 0))
topButton("collapse", U(1, -8, 0.5, 0), V2(1, 0.5), function() setMenu(false) end)
topButton("theme", U(1, -36, 0.5, 0), V2(1, 0.5))
topButton("lang", U(1, -64, 0.5, 0), V2(1, 0.5))
topButton("star", U(1, -92, 0.5, 0), V2(1, 0.5))
-- window drag
do
local dragging, startPos, startInput
top.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging = true; startPos = win.Position; startInput = i.Position
end
end)
UIS.InputChanged:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
local d = i.Position - startInput
local s = uiScale.Scale
win.Position = U(startPos.X.Scale, startPos.X.Offset + d.X / s, startPos.Y.Scale, startPos.Y.Offset + d.Y / s)
end
end)
UIS.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
end
-- content
scroll = mk("ScrollingFrame", {
BackgroundTransparency = 1, Position = U(0, SIDE_W, 0, TOP_H), Size = U(1, -SIDE_W, 1, -TOP_H),
CanvasSize = U(), AutomaticCanvasSize = AY, ScrollBarThickness = 3, ScrollBarImageColor3 = C.off,
ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true,
}, win)
pad(scroll, 12, 10, 12, 12)
local cols = {}
for i = 1, 3 do
cols[i] = mk("Frame", {
BackgroundTransparency = 1, AutomaticSize = AY,
Position = U((i - 1) / 3, (i - 1) * 3, 0, 0), Size = U(1 / 3, -7, 0, 0),
}, scroll)
list(cols[i], 10)
end
local emptyLbl = txt(scroll, "", 12, C.sub, F, U(0, 0, 0, 20), U(1, 0, 0, 40), TC)
emptyLbl.Visible = false
local conns = {}
local function track(c) table.insert(conns, c); return c end
local function lockScroll(v) scroll.ScrollingEnabled = not v end
local function applyVisual(m)
if not m.ui then return end
tween(m.ui.knob, { Position = m.enabled and U(1, -14, 0.5, -6) or U(0, 2, 0.5, -6), BackgroundColor3 = m.enabled and C.bg or C.sub }, 0.12)
tween(m.ui.sw, { BackgroundColor3 = m.enabled and C.on or C.off }, 0.12)
tween(m.ui.name, { TextColor3 = m.enabled and C.text or C.sub }, 0.12)
tween(m.ui.body, { GroupTransparency = m.enabled and 0 or 0.55 }, 0.12)
end
local function setEnabled(m, v)
if m == sysGui then setMenu(v); return end
m.enabled = v
applyVisual(m)
notify(m.name, v and "Вкл" or "Выкл")
local h = Hooks[m.name]
if h then task.spawn(h, v, m.values) end
refreshHud()
end
local function fireHook(m)
local h = Hooks[m.name]
if h and m.enabled then task.spawn(h, true, m.values) end
end
local function newRow(parent, order)
local r = mk("Frame", { BackgroundTransparency = 1, AutomaticSize = AY, Size = U(1, 0, 0, 0), LayoutOrder = order or 0 }, parent)
list(r, 4)
return r
end
local function titleRow(r, s, key)
local t = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, 16), LayoutOrder = 1 }, r)
icon(key, t, U(0, 0, 0.5, 0), 5, C.sub)
txt(t, s.name, 12, C.text, F, U(0, 14, 0, 0), U(1, -14, 1, 0))
if s.desc and s.desc ~= "" then
mk("TextLabel", {
BackgroundTransparency = 1, Text = s.desc, TextColor3 = C.sub, TextSize = 10, Font = F, TextWrapped = true,
TextXAlignment = TL, TextYAlignment = Enum.TextYAlignment.Top,
AutomaticSize = AY, Size = U(1, 0, 0, 0), LayoutOrder = 2,
}, r)
end
return t
end
local function buildSlider(m, s, parent)
local r = newRow(parent)
local t = titleRow(r, s, "slider")
local val = txt(t, "", 11, C.text, F, U(1, -70, 0, 0), U(0, 70, 1, 0), TR)
t:FindFirstChildWhichIsA("TextLabel").Size = U(1, -84, 1, 0)
local holder = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, 14), LayoutOrder = 3 }, r)
local track_ = mk("Frame", { BackgroundColor3 = C.off, AnchorPoint = V2(0, 0.5), Position = U(0, 0, 0.5, 0), Size = U(1, 0, 0, 3) }, holder)
round(track_, 3)
local fill = mk("Frame", { BackgroundColor3 = C.on, Size = U(0, 0, 1, 0) }, track_)
round(fill, 3)
local knob = mk("Frame", { BackgroundColor3 = C.text, AnchorPoint = V2(0.5, 0.5), Position = U(0, 0, 0.5, 0), Size = UO(7, 7) }, track_)
round(knob, 7)
local hit = mk("TextButton", { BackgroundTransparency = 1, Position = U(0, -4, 0, -2), Size = U(1, 8, 1, 4) }, holder)
local function show(v)
local a = (v - s.min) / (s.max - s.min)
fill.Size = U(a, 0, 1, 0)
knob.Position = U(a, 0, 0.5, 0)
val.Text = string.format("%." .. s.dec .. "f%s", v, s.suf)
end
local function set(v)
m.values[s.name] = v
show(v)
if m == themeModule and s.name == "Размер GUI" then guiScale = v; fitScale() end
fireHook(m)
end
show(m.values[s.name])
local dragging = false
local function fromX(x)
local a = math.clamp((x - track_.AbsolutePosition.X) / math.max(track_.AbsoluteSize.X, 1), 0, 1)
local step = 10 ^ -s.dec
local v = s.min + (s.max - s.min) * a
v = math.floor(v / step + 0.5) * step
set(math.clamp(v, s.min, s.max))
end
hit.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging = true; lockScroll(true); fromX(i.Position.X)
end
end)
track(UIS.InputChanged:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
end))
track(UIS.InputEnded:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
dragging = false; lockScroll(false)
end
end))
end
local function buildCheck(m, s, parent)
local r = newRow(parent)
local t = titleRow(r, s, "check")
local box = mk("TextButton", { BackgroundColor3 = C.field,
AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = UO(15, 15),
}, t)
round(box, 4)
local st = stroke(box, C.off)
local mark = txt(box, "✓", 10, C.bg, FB, nil, nil, TC)
t:FindFirstChildWhichIsA("TextLabel").Size = U(1, -34, 1, 0)
local function show()
local v = m.values[s.name]
tween(box, { BackgroundColor3 = v and RGB(190, 190, 194) or C.field }, 0.1)
st.Color = v and RGB(190, 190, 194) or C.off
mark.Visible = v
end
show()
box.MouseButton1Click:Connect(function()
m.values[s.name] = not m.values[s.name]
show()
if m == themeModule and s.name == "Гуи блюр" and menuOpen then tween(blur, { Size = m.values[s.name] and 14 or 0 }, 0.2) end
fireHook(m)
end)
end
local function buildDrop(m, s, parent)
local r = newRow(parent)
titleRow(r, s, "drop")
local btn = mk("TextButton", { BackgroundColor3 = C.field, Size = U(1, 0, 0, 28), LayoutOrder = 3 }, r)
round(btn, 7); stroke(btn, C.stroke)
hover(btn, C.field, C.hover)
local cur = txt(btn, m.values[s.name], 12, C.text, F, U(0, 11, 0, 0), U(1, -30, 1, 0))
local ch = icon("chevron", btn, U(1, -18, 0.5, 0), 4, C.sub)
local opts = mk("Frame", { BackgroundColor3 = C.field, AutomaticSize = AY, Size = U(1, 0, 0, 0), Visible = false, LayoutOrder = 4 }, r)
round(opts, 7); stroke(opts, C.stroke); list(opts, 0); pad(opts, 0, 3, 0, 3)
for _, o in ipairs(s.opts) do
local ob = mk("TextButton", { Text = o, BackgroundColor3 = C.sel, BackgroundTransparency = 1, TextColor3 = C.sub, TextSize = 12, Font = F, TextXAlignment = TL, Size = U(1, -6, 0, 24) }, opts)
round(ob, 5); pad(ob, 8, 0, 0, 0)
ob.MouseEnter:Connect(function() tween(ob, { BackgroundTransparency = 0 }, 0.08); ob.TextColor3 = C.text end)
ob.MouseLeave:Connect(function() tween(ob, { BackgroundTransparency = 1 }, 0.08); ob.TextColor3 = C.sub end)
ob.MouseButton1Click:Connect(function()
m.values[s.name] = o; cur.Text = o; opts.Visible = false
fireHook(m)
end)
end
btn.MouseButton1Click:Connect(function() opts.Visible = not opts.Visible end)
end
local function buildBind(m, s, parent)
local r = newRow(parent)
titleRow(r, s, "bind")
local btn = mk("TextButton", { BackgroundColor3 = C.sel, Size = U(1, 0, 0, 28), LayoutOrder = 3 }, r)
round(btn, 7)
hover(btn, C.sel, C.chip)
icon("keybind", btn, U(0.5, -28, 0.5, 0), 5, C.sub)
local lbl = txt(btn, bindText(m.values[s.name]), 12, C.text, F, U(0, 0, 0, 0), U(1, 0, 1, 0), TC)
icon("refresh", btn, U(1, -20, 0.5, 0), 5, C.sub)
btn.MouseButton1Click:Connect(function()
lbl.Text = "..."
listening = function(k)
m.values[s.name] = k
lbl.Text = bindText(k)
fireHook(m)
end
end)
end
local SWATCH = { "#BDBDBD", "#0D0D0D", "#E5484D", "#F76B15", "#EAB308", "#30A46C", "#3B82F6" }
local function buildColor(m, s, parent)
local r = newRow(parent)
local t = titleRow(r, s, "color")
t:FindFirstChildWhichIsA("TextLabel").Size = U(1, -80, 1, 0)
local tag = mk("Frame", { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = UO(60, 16) }, t)
round(tag, 4)
local tagL = txt(tag, "", 10, C.text, F, nil, nil, TC)
local function show()
local h = m.values[s.name]
local c = hex(h)
tag.BackgroundColor3 = c:Lerp(Color3.new(0, 0, 0), 0.72)
tagL.TextColor3 = c:Lerp(Color3.new(1, 1, 1), 0.15)
tagL.Text = h:upper()
end
show()
local row = mk("Frame", { BackgroundColor3 = C.field, Size = U(1, 0, 0, 30), LayoutOrder = 3 }, r)
round(row, 7); stroke(row, C.stroke)
local lay = list(row, 7, FH)
lay.VerticalAlignment = Enum.VerticalAlignment.Center
pad(row, 9, 0, 0, 0)
for _, h in ipairs(SWATCH) do
local d = mk("TextButton", { BackgroundColor3 = hex(h), Size = UO(14, 14) }, row)
round(d, 14)
d.MouseButton1Click:Connect(function() m.values[s.name] = h; show(); fireHook(m) end)
end
local pen = mk("TextButton", { BackgroundTransparency = 1, Size = UO(18, 14) }, row)
icon("pencil", pen, U(0, 3, 0.5, 0), 5, C.sub)
pen.MouseButton1Click:Connect(function()
local c = Color3.fromHSV(math.random(), 0.7, 1)
m.values[s.name] = string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
show(); fireHook(m)
end)
end
local function buildSeg(m, s, parent)
local r = mk("Frame", { BackgroundColor3 = C.field, Size = U(1, 0, 0, 30) }, parent)
round(r, 7); stroke(r, C.stroke)
local inner = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 1, 0) }, r)
pad(inner, 3, 3, 3, 3)
local btns = {}
local n = #s.opts
local function show()
for o, b in pairs(btns) do
local on = (m.values[s.name] == o)
tween(b, { BackgroundTransparency = on and 0 or 1 }, 0.1)
b.TextColor3 = on and C.text or C.sub
end
end
for i, o in ipairs(s.opts) do
local b = mk("TextButton", { Text = o, BackgroundColor3 = C.chip, BackgroundTransparency = 1, TextColor3 = C.sub, TextSize = 11, Font = F, Size = U(1 / n, 0, 1, 0), Position = U((i - 1) / n, 0, 0, 0) }, inner)
round(b, 5)
b.MouseButton1Click:Connect(function() m.values[s.name] = o; show(); fireHook(m) end)
btns[o] = b
end
show()
end
local function buildButton(m, s, parent)
local b = mk("TextButton", { BackgroundColor3 = C.field, Size = U(1, 0, 0, 30) }, parent)
round(b, 7); stroke(b, C.stroke)
hover(b, C.field, C.hover)
icon("button", b, U(0.5, -(#s.name * 3 + 14), 0.5, 0), 5, C.sub)
txt(b, s.name, 12, C.text, F, nil, nil, TC)
b.MouseButton1Click:Connect(function()
if m == hudModule then resetHud() end
notify(s.name, "OK")
end)
end
local function buildList(m, s, parent)
local box = mk("Frame", { BackgroundColor3 = C.field, AutomaticSize = AY, Size = U(1, 0, 0, 0) }, parent)
round(box, 8); stroke(box, C.line); list(box, 0); pad(box, 8, 6, 8, 6)
for i, it in ipairs(s.items) do
local row = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, 20), LayoutOrder = i }, box)
local c = hex(it[2])
icon("item", row, U(0, 0, 0.5, 0), 5, c)
txt(row, it[1], 10, C.sub, F, U(0, 16, 0, 0), U(1, -110, 1, 0))
local tag = mk("Frame", { AnchorPoint = V2(1, 0.5), Position = U(1, -50, 0.5, 0), Size = UO(52, 14), BackgroundColor3 = c:Lerp(Color3.new(0, 0, 0), 0.75) }, row)
round(tag, 3)
txt(tag, it[2]:upper(), 8, c, F, nil, nil, TC)
local pen = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = V2(1, 0.5), Position = U(1, -30, 0.5, 0), Size = UO(14, 14) }, row)
icon("pencil", pen, U(0, 0, 0.5, 0), 4, C.dim)
local on = true
local sw = mk("TextButton", { BackgroundColor3 = C.off, AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = UO(22, 12) }, row)
round(sw, 12)
local kn = mk("Frame", { BackgroundColor3 = C.text, Position = U(1, -11, 0.5, -5), Size = UO(10, 10) }, sw)
round(kn, 10)
sw.MouseButton1Click:Connect(function()
on = not on
tween(kn, { Position = on and U(1, -11, 0.5, -5) or U(0, 1, 0.5, -5), BackgroundColor3 = on and C.text or C.sub }, 0.1)
end)
end
end
local function buildCard(m, parent)
local card = mk("Frame", { BackgroundColor3 = C.card, AutomaticSize = AY, Size = U(1, 0, 0, 0) }, parent)
round(card, 10); stroke(card, C.stroke); list(card, 0)
local nameL, sw, knob
if not m.noHeader then
local head = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, 40), LayoutOrder = 1 }, card)
icon("module", head, U(0, 12, 0.5, 0), 6, C.sub)
nameL = txt(head, m.name, 13, m.enabled and C.text or C.sub, F, U(0, 31, 0, 0), U(1, m.noToggle and -40 or -150, 1, 0))
if not m.noToggle then
sw = mk("TextButton", { BackgroundColor3 = m.enabled and C.on or C.off, AnchorPoint = V2(1, 0.5), Position = U(1, -12, 0.5, 0), Size = UO(28, 16) }, head)
round(sw, 16)
knob = mk("Frame", { BackgroundColor3 = m.enabled and C.bg or C.sub, Position = m.enabled and U(1, -14, 0.5, -6) or U(0, 2, 0.5, -6), Size = UO(12, 12) }, sw)
round(knob, 12)
sw.MouseButton1Click:Connect(function() setEnabled(m, not m.enabled) end)
local star = mk("TextButton", { BackgroundTransparency = 1, AnchorPoint = V2(1, 0.5), Position = U(1, -46, 0.5, 0), Size = UO(16, 16) }, head)
local sic = icon("favorite", star, U(0, 2, 0.5, 0), 6, m.fav and C.text or C.dim)
star.MouseButton1Click:Connect(function() m.fav = not m.fav; tint(sic, m.fav and C.text or C.dim) end)
local chip = mk("TextButton", { BackgroundColor3 = C.chip, AnchorPoint = V2(1, 0.5), Position = U(1, -68, 0.5, 0), Size = UO(52, 18) }, head)
round(chip, 5)
icon("keybind", chip, U(0, 4, 0.5, 0), 5, C.dim)
local chipL = txt(chip, bindText(m.bind), 9, C.sub, F, U(0, 16, 0, 0), U(1, -18, 1, 0), TC)
m.setChip = function() chipL.Text = bindText(m.bind) end
chip.MouseButton1Click:Connect(function()
chipL.Text = "..."
listening = function(k) m.bind = k; chipL.Text = bindText(k); refreshHud() end
end)
end
end
local body = mk("CanvasGroup", {
BackgroundTransparency = 1, AutomaticSize = AY, Size = U(1, 0, 0, 0),
LayoutOrder = 2, GroupTransparency = (m.enabled or m.noHeader) and 0 or 0.55,
}, card)
if #m.settings > 0 then
local inner = mk("Frame", { BackgroundTransparency = 1, AutomaticSize = AY, Size = U(1, 0, 0, 0) }, body)
list(inner, 11); pad(inner, 12, m.noHeader and 12 or 4, 12, 13)
if not m.noHeader then
mk("Frame", { BackgroundColor3 = C.line, Size = U(1, 0, 0, 1) }, body)
inner.Position = U(0, 0, 0, 1)
mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, 3) }, inner)
end
for i, s in ipairs(m.settings) do
if s.t == "slider" then buildSlider(m, s, inner)
elseif s.t == "check" then buildCheck(m, s, inner)
elseif s.t == "drop" then buildDrop(m, s, inner)
elseif s.t == "bind" then buildBind(m, s, inner)
elseif s.t == "color" then buildColor(m, s, inner)
elseif s.t == "seg" then buildSeg(m, s, inner)
elseif s.t == "button" then buildButton(m, s, inner)
elseif s.t == "list" then buildList(m, s, inner) end
end
end
if not m.noHeader then m.ui = { sw = sw, knob = knob, name = nameL, body = body } end
return card
end
local currentPage = "All"
local colCount = { 0, 0, 0 }
function renderPage(page)
currentPage = page
pageTitle.Text = page
for k, n in pairs(navBtns) do
local on = (k == page)
n.sel = on
n.b.BackgroundTransparency = on and 0 or 1
n.tl.TextColor3 = on and C.text or C.sub
tint(n.ic, on and C.text or C.sub)
end
for _, c in ipairs(cols) do
for _, ch in ipairs(c:GetChildren()) do
if ch:IsA("Frame") then ch:Destroy() end
end
end
for _, m in ipairs(modules) do m.ui = nil end
for _, c in ipairs(conns) do c:Disconnect() end
conns = {}
lockScroll(false)
scroll.CanvasPosition = V2()
emptyLbl.Visible = false
if page == "Settings" then
buildCard(settingsMod, cols[1])
return
end
for _, p in ipairs(PAGES) do
if p[1] == page then
local label = (page == "Friends") and "Добавить" or "Создать"
buildCard(pageCard(label), cols[1])
return
end
end
local rr = 0
local function place(m, forceCol)
local ci = forceCol or ((rr % 3) + 1)
rr = rr + 1
buildCard(m, cols[ci])
end
if page == "All" then
for _, cat in ipairs(CAT_ORDER) do
for _, m in ipairs(modules) do
if m.cat == cat then place(m) end
end
end
else
for _, m in ipairs(modules) do
if m.cat == page then place(m, m.col) end
end
end
end
local pal = mk("TextButton", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, Size = US(1, 1), Visible = false, ZIndex = 30 }, win)
local pbox = mk("Frame", { BackgroundColor3 = C.card, AnchorPoint = V2(0.5, 0), Position = U(0.5, 70, 0, 80), Size = UO(310, 250), ZIndex = 31 }, pal)
round(pbox, 10); stroke(pbox, C.stroke)
local pbHead = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, 40), ZIndex = 31 }, pbox)
icon("search", pbHead, U(0, 12, 0.5, 0), 6, C.sub)
local pbox_tb = mk("TextBox", {
BackgroundTransparency = 1, ClearTextOnFocus = false, PlaceholderText = "Введите команду или поиск...", PlaceholderColor3 = C.sub,
TextColor3 = C.text, TextSize = 12, Font = F, TextXAlignment = TL, Position = U(0, 32, 0, 0), Size = U(1, -40, 1, 0), ZIndex = 32,
}, pbHead)
mk("Frame", { BackgroundColor3 = C.line, Position = U(0, 0, 1, -1), Size = U(1, 0, 0, 1), ZIndex = 31 }, pbHead)
local plist = mk("ScrollingFrame", { BackgroundTransparency = 1, Position = U(0, 0, 0, 41), Size = U(1, 0, 1, -41), CanvasSize = U(), AutomaticCanvasSize = AY, ScrollBarThickness = 2, ScrollBarImageColor3 = C.off, ZIndex = 31 }, pbox)
list(plist, 0); pad(plist, 6, 6, 6, 6)
local function closePalette() pal.Visible = false; pbox_tb:ReleaseFocus() end
pal.MouseButton1Click:Connect(closePalette)
local palOrder = 0
local function palSection(t)
palOrder = palOrder + 1
local l = txt(plist, t, 10, C.sub, F, nil, U(1, 0, 0, 22), nil)
l.LayoutOrder = palOrder; l.ZIndex = 32
pad(l, 8, 4, 0, 0)
end
local function palItem(iconKey, label, right, cb)
palOrder = palOrder + 1
local b = mk("TextButton", { BackgroundColor3 = C.sel, BackgroundTransparency = 1, Size = U(1, 0, 0, 28), LayoutOrder = palOrder, ZIndex = 32 }, plist)
round(b, 6)
local ic = icon(iconKey, b, U(0, 8, 0.5, 0), 5, C.sub); ic.ZIndex = 33
local l = txt(b, label, 12, C.text, F, U(0, 26, 0, 0), U(1, -80, 1, 0)); l.ZIndex = 33
if right then
local chip = mk("Frame", { BackgroundColor3 = C.chip, AnchorPoint = V2(1, 0.5), Position = U(1, -8, 0.5, 0), Size = UO(40, 16), ZIndex = 33 }, b)
round(chip, 4)
local cl = txt(chip, right, 9, C.sub, F, nil, nil, TC); cl.ZIndex = 34
end
b.MouseEnter:Connect(function() tween(b, { BackgroundTransparency = 0 }, 0.08) end)
b.MouseLeave:Connect(function() tween(b, { BackgroundTransparency = 1 }, 0.08) end)
b.MouseButton1Click:Connect(function() closePalette(); cb() end)
end
local function findModule(name)
for _, m in ipairs(modules) do if m.name == name then return m end end
end
local function palBuild()
for _, ch in ipairs(plist:GetChildren()) do
if ch:IsA("GuiObject") then ch:Destroy() end
end
palOrder = 0
local q = pbox_tb.Text:lower()
if q == "" then
palSection("Предложения")
for i, n in ipairs({ "Saturation", "FakeLag" }) do
local m = findModule(n)
palItem(CATS[1][2], m.cat .. "  ›  " .. m.name, "Ctrl " .. i, function() renderPage(m.cat) end)
end
palSection("Категории")
for i = 2, #CATS do
local c = CATS[i]
palItem(c[2], c[1], nil, function() renderPage(c[1]) end)
end
else
palSection("Модули")
local n = 0
for _, m in ipairs(modules) do
if m.name:lower():find(q, 1, true) and n < 20 then
n = n + 1
palItem("module", m.cat .. "  ›  " .. m.name, nil, function() renderPage(m.cat) end)
end
end
if n == 0 then palSection("Ничего не найдено") end
end
end
function openPalette()
pal.Visible = true
pbox_tb.Text = ""
palBuild()
pbox_tb:CaptureFocus()
end
pbox_tb:GetPropertyChangedSignal("Text"):Connect(palBuild)
local hudActive = {}
function setMenu(v)
menuOpen = v
sysGui.enabled = v
applyVisual(sysGui)
if v then
win.Visible = true
tween(win, { GroupTransparency = 0 }, 0.16)
else
closePalette()
tween(win, { GroupTransparency = 1 }, 0.12)
task.delay(0.13, function() if not menuOpen then win.Visible = false end end)
end
local blurOn = themeModule.values["Гуи блюр"]
tween(blur, { Size = (v and blurOn) and 14 or 0 }, 0.2)
for _, f in ipairs(hudActive) do f.Active = v end
refreshHud()
end
local function hudDrag(frame)
frame.Active = false
table.insert(hudActive, frame)
frame:SetAttribute("def", frame.Position)
local dragging, sp, si
frame.InputBegan:Connect(function(i)
if menuOpen and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
dragging = true; sp = frame.Position; si = i.Position
end
end)
UIS.InputChanged:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
local d = i.Position - si
frame.Position = U(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
end
end)
UIS.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)
end
resetHud = function()
for _, f in ipairs(hudActive) do f.Position = f:GetAttribute("def") end
end
local function setR(f, r) f:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, r) end
local function hudBox(parent, props)
local f = mk("Frame", props, parent)
f.BackgroundColor3 = C.hud
f.BackgroundTransparency = 0.1
f.BorderSizePixel = 0
round(f, 8); stroke(f, RGB(30, 30, 33))
return f
end
-- пилюля-заголовок
local function headPill(parent, key, label, order)
local p = hudBox(parent, { AutomaticSize = AX, Size = UO(0, 19), LayoutOrder = order or 1 })
setR(p, 10)
icon(key, p, U(0, 7, 0.5, 0), 5, C.sub)
local l = mk("TextLabel", { BackgroundTransparency = 1, Text = label, TextColor3 = C.text, TextSize = 10, Font = FB, AutomaticSize = AX, Position = U(0, 20, 0, 0), Size = U(0, 0, 1, 0) }, p)
pad(l, 0, 0, 9, 0)
return p, l
end
-- панель: заголовок-пилюля по центру + тело со списком
local function panel(key, title, pos, width)
local g = mk("Frame", { BackgroundTransparency = 1, AutomaticSize = AY, Position = pos, Size = UO(width, 0) }, hud)
list(g, 4, nil, HC)
headPill(g, key, title, 1)
local body = hudBox(g, { AutomaticSize = AY, Size = U(1, 0, 0, 0), LayoutOrder = 2 })
list(body, 0); pad(body, 0, 4, 0, 4)
hudDrag(g)
return g, body
end
local function panelRow(body, left, right, dotCol, rightCol, tagBg)
local r = mk("Frame", { BackgroundTransparency = 1, Size = U(1, 0, 0, 20) }, body)
icon("item", r, U(0, 7, 0.5, 0), 5, dotCol or C.sub)
txt(r, left, 9, C.text, FB, U(0, 22, 0, 0), U(1, -72, 1, 0))
if right then
if tagBg then
local tag = mk("Frame", { BackgroundColor3 = tagBg, AnchorPoint = V2(1, 0.5), Position = U(1, -7, 0.5, 0), Size = UO(38, 12) }, r)
round(tag, 3)
txt(tag, right, 8, rightCol or C.text, F, nil, nil, TC)
else
txt(r, right, 9, rightCol or C.sub, F, U(1, -52, 0, 0), U(0, 46, 1, 0), TR)
end
end
return r
end
-- watermark
local wm = hudBox(hud, { AutomaticSize = AX, Position = U(0.058, 0, 0, 40), Size = UO(0, 22) })
setR(wm, 11)
local wmLay = list(wm, 10, FH)
wmLay.VerticalAlignment = Enum.VerticalAlignment.Center
pad(wm, 10, 0, 12, 0)
local function wmCell(key, label, order)
local c = mk("Frame", { BackgroundTransparency = 1, AutomaticSize = AX, Size = UO(0, 22), LayoutOrder = order }, wm)
icon(key, c, U(0, 0, 0.5, 0), 5, C.sub)
return mk("TextLabel", { BackgroundTransparency = 1, Text = label, TextColor3 = C.text, TextSize = 10, Font = FB, AutomaticSize = AX, Position = U(0, 14, 0, 0), Size = U(0, 0, 1, 0) }, c)
end
local wmName = wmCell("logo", NAME, 1)
local wmFps = wmCell("info", "0 FPS", 2)
local wmPing = wmCell("info", "0 MS", 3)
local wmSpd = wmCell("info", "0.0 B/S", 4)
hudDrag(wm)
-- координаты
local xyz = hudBox(hud, { AutomaticSize = AX, Position = U(0.848, 0, 0.14, 0), Size = UO(0, 18) })
setR(xyz, 9)
local xyzL = mk("TextLabel", { BackgroundTransparency = 1, Text = "X 0  Y 0  Z 0", TextColor3 = C.text, TextSize = 9, Font = F, RichText = true, AutomaticSize = AX, Size = U(0, 0, 1, 0) }, xyz)
pad(xyzL, 9, 0, 9, 0)
hudDrag(xyz)
-- Cooldowns
local gCool, bCool = panel("cooldowns", "Cooldowns", U(0.285, 0, 0, 72), 160)
panelRow(bCool, "Ender Pearl", "5s", hex("#6A5CFF"), C.sub)
panelRow(bCool, "Chorus Fruit", "2.3s", hex("#B38CFF"), C.sub)
-- Potions
local gPot, bPot = panel("potions", "Potions", U(0.043, 0, 0.207, 0), 161)
panelRow(bPot, "Speed II", "1:30", hex("#5CB8FF"), C.sub)
panelRow(bPot, "Strength", "0:45", hex("#E5484D"), C.sub)
panelRow(bPot, "Resistance", "0:30", hex("#8E8EA0"), C.sub)
panelRow(bPot, "Ассасинка", "0:58", hex("#9B7BFF"), C.sub)
-- Keybinds (живой список)
local gKb, bKb = panel("keybinds", "Keybinds", U(0.143, 0, 0.485, 0), 161)
local kbRows = {}
-- Staff
local gStaff, bStaff = panel("staff", "Staff", U(0.817, 0, 0.485, 0), 160)
panelRow(bStaff, "AdminExample", "Admin", C.dim, C.text, hex("#7A1F24"))
panelRow(bStaff, "ModerExample [V]", "Moder", C.dim, C.text, hex("#1F4A7A"))
panelRow(bStaff, "HelperExample", "Helper", C.dim, C.text, hex("#1F6B3A"))
-- Waypoints
local gWay, bWay = panel("waypoints", "Waypoints", U(0.708, 0, 0.743, 0), 160)
panelRow(bWay, "База", "20м", C.sub, C.sub)
panelRow(bWay, "Шахта", "13км", C.sub, C.sub)
panelRow(bWay, "Спавн", "350м", C.sub, C.sub)
-- Use Tracker
local gTr, bTr = panel("tracker", "Use Tracker", U(0.21, 0, 0.718, 0), 160)
panelRow(bTr, "Чарка", "142с", hex("#E5484D"), C.sub)
panelRow(bTr, "Трапка", "8:04", hex("#3B82F6"), C.sub)
-- предметы-бинды
local chips = mk("Frame", { BackgroundTransparency = 1, AutomaticSize = AX, Position = U(0.622, 0, 0.275, 0), Size = UO(0, 16) }, hud)
list(chips, 4, FH)
for i, c in ipairs({ { "x2", "F" }, { "x16", "R" }, { "x5", "MB5" } }) do
local p = hudBox(chips, { AutomaticSize = AX, Size = UO(0, 16), LayoutOrder = i })
setR(p, 8)
icon("item", p, U(0, 6, 0.5, 0), 4, C.sub)
local l = mk("TextLabel", { BackgroundTransparency = 1, Text = c[1] .. "  <font color='#6c6c72'>" .. c[2] .. "</font>", RichText = true, TextColor3 = C.text, TextSize = 8, Font = FB, AutomaticSize = AX, Position = U(0, 15, 0, 0), Size = U(0, 0, 1, 0) }, p)
pad(l, 0, 0, 7, 0)
end
hudDrag(chips)
-- Target HUD
local tgt = mk("Frame", { BackgroundTransparency = 1, Position = U(0.434, 0, 0.723, 0), Size = UO(190, 44) }, hud)
local tav = mk("Frame", { BackgroundColor3 = hex("#F08A24"), Size = UO(40, 40), Position = U(0, 0, 0, 2) }, tgt)
round(tav, 6); stroke(tav, RGB(60, 60, 64))
local tpn = hudBox(tgt, { Position = U(0, 48, 0, 0), Size = U(1, -48, 1, 0) })
txt(tpn, "Frakr", 9, C.text, FB, U(0, 8, 0, 4), U(1, -60, 0, 12))
local tag = mk("Frame", { BackgroundColor3 = hex("#1F6B3A"), AnchorPoint = V2(1, 0), Position = U(1, -6, 0, 5), Size = UO(26, 11) }, tpn)
round(tag, 3)
txt(tag, "20", 8, C.text, F, nil, nil, TC)
local hbar = mk("Frame", { BackgroundColor3 = RGB(30, 30, 33), Position = U(0, 8, 0, 24), Size = U(1, -16, 0, 6) }, tpn)
round(hbar, 3)
local hfill = mk("Frame", { BackgroundColor3 = hex("#30A46C"), Size = U(0.8, 0, 1, 0) }, hbar)
round(hfill, 3)
hudDrag(tgt)
-- счётчики над хотбаром
local cnt = hudBox(hud, { AutomaticSize = AX, AnchorPoint = V2(0.5, 0), Position = U(0.42, 0, 0.885, 0), Size = UO(0, 16) })
setR(cnt, 8)
local cl = list(cnt, 10, FH); cl.VerticalAlignment = Enum.VerticalAlignment.Center
pad(cnt, 8, 0, 8, 0)
for i, c in ipairs({ { "363", "#3CC8D8" }, { "528", "#3CC8D8" }, { "495", "#3CC8D8" }, { "429", "#3CC8D8" } }) do
local cell = mk("Frame", { BackgroundTransparency = 1, AutomaticSize = AX, Size = UO(0, 16), LayoutOrder = i }, cnt)
icon("item", cell, U(0, 0, 0.5, 0), 5, hex(c[2]))
mk("TextLabel", { BackgroundTransparency = 1, Text = c[1], TextColor3 = C.text, TextSize = 9, Font = FB, AutomaticSize = AX, Position = U(0, 13, 0, 0), Size = U(0, 0, 1, 0) }, cell)
end
hudDrag(cnt)
-- прицел
local cross = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(14, 14) }, hud)
mk("Frame", { BackgroundColor3 = C.cross, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U(1, 0, 0, 2) }, cross)
mk("Frame", { BackgroundColor3 = C.cross, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U(0, 2, 1, 0) }, cross)
-- уведомления
local toasts = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 72), Size = UO(300, 200) }, hud)
list(toasts, 4, nil, HC)
local toastN = 0
notify = function(a, b)
toastN = toastN + 1
local p = hudBox(toasts, { AutomaticSize = AX, Size = UO(0, 20), LayoutOrder = toastN, BackgroundTransparency = 1 })
setR(p, 10)
local ic = icon("info", p, U(0, 8, 0.5, 0), 5, C.text)
tint(ic, C.text)
local l = mk("TextLabel", { BackgroundTransparency = 1, Text = a .. " <b>" .. b .. "</b>", RichText = true, TextColor3 = C.text, TextTransparency = 1, TextSize = 10, Font = F, AutomaticSize = AX, Position = U(0, 22, 0, 0), Size = U(0, 0, 1, 0) }, p)
pad(l, 0, 0, 10, 0)
tween(p, { BackgroundTransparency = 0.1 }, 0.15); tween(l, { TextTransparency = 0 }, 0.15)
task.delay(2, function()
tween(p, { BackgroundTransparency = 1 }, 0.25); tween(l, { TextTransparency = 1 }, 0.25)
task.wait(0.3)
p:Destroy()
end)
end
refreshHud = function()
for _, r in ipairs(kbRows) do r:Destroy() end
kbRows = {}
for _, m in ipairs(modules) do
if m.bind and m ~= sysGui then
local r = panelRow(bKb, m.name, bindText(m.bind), m.enabled and C.text or C.dim, C.sub)
table.insert(kbRows, r)
end
end
gKb.Visible = #kbRows > 0
end
-- live
local acc = 0
RS.RenderStepped:Connect(function(dt)
acc = acc + dt
if acc < 0.4 then return end
local fps = math.floor(1 / math.max(dt, 1e-3) + 0.5)
local ping = 0
pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
wmFps.Text = fps .. " FPS"
wmPing.Text = ping .. " MS"
local ch = lp.Character
local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
if hrp then
local p = hrp.Position
xyzL.Text = string.format("<font color='#6c6c72'>X</font> %d  <font color='#6c6c72'>Y</font> %d  <font color='#6c6c72'>Z</font> %d", p.X, p.Y, p.Z)
wmSpd.Text = string.format("%.1f B/S", hrp.AssemblyLinearVelocity.Magnitude)
end
acc = 0
end)
UIS.InputBegan:Connect(function(i, gp)
if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
if listening then
local cb = listening
listening = nil
cb(i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode or nil)
return
end
if i.KeyCode == Enum.KeyCode.Escape and pal.Visible then closePalette() return end
if gp then return end
for _, m in ipairs(modules) do
if m.bind == i.KeyCode then setEnabled(m, not m.enabled) end
end
end)
local openBtn = mk("TextButton", { BackgroundColor3 = C.bg, AnchorPoint = V2(1, 0), Position = U(1, -10, 0, 44), Size = UO(32, 32) }, gui)
round(openBtn, 16); stroke(openBtn, C.stroke)
icon("logo", openBtn, U(0.5, -8, 0.5, 0), 8, C.text)
openBtn.MouseButton1Click:Connect(function() setMenu(not menuOpen) end)
local tm
for _, m in ipairs(modules) do if m.name == "TargetESP" then tm = m end end
local function ring(ch)
local hrp = ch:FindFirstChild("HumanoidRootPart")
if not hrp then return end
local v = tm.values
local o = hrp:FindFirstChild("SDLS_Ring")
if o then o:Destroy() end
local sz = v["Радиус"] * 6
local bb = mk("BillboardGui", { Name = "SDLS_Ring", Adornee = hrp, AlwaysOnTop = true, LightInfluence = 0, Size = US(sz, sz) }, hrp)
local im = mk("ImageLabel", { BackgroundTransparency = 1, Image = ICONS.ring, ImageColor3 = hex(v["Цвет"]), AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = US(1, 1) }, bb)
local d = v["Длительность"]
TS:Create(im, TweenInfo.new(d, Enum.EasingStyle.Linear), { Rotation = 360 * v["Скорость"] * d, ImageTransparency = 1 }):Play()
task.delay(d, function() bb:Destroy() end)
end
UIS.InputBegan:Connect(function(i, gp)
if gp or not tm or not tm.enabled then return end
local t = i.UserInputType
if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
local tg = lp:GetMouse().Target
local ch = tg and tg:FindFirstAncestorOfClass("Model")
local pl = ch and Players:GetPlayerFromCharacter(ch)
if pl and pl ~= lp then ring(ch) end
end)
renderPage("All")
refreshHud()
notify("Пример", "Уведомления")
