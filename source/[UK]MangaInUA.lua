MangaInUA = Parser:new("Manga.in.ua", "https://manga.in.ua", "UKR", "MANGAINUA", 1)

MangaInUA.GenreValues = {
	["Божевілля"] = 53,
	["Бойовик"] = 12,
	["Бойові мистецтва"] = 13,
	["Буденність"] = 26,
	["Вампіри"] = 14,
	["Гарем"] = 15,
	["Демони"] = 52,
	["Детектив"] = 16,
	["Джьосей"] = 10,
	["Для дітей"] = 3,
	["Доджінші"] = 18,
	["Драма"] = 19,
	["Еччі"] = 39,
	["Жахи"] = 35,
	["Зміна статі"] = 44,
	["Ігри"] = 51,
	["Ісекай"] = 63,
	["Історія"] = 20,
	["Іяшікей"] = 62,
	["Йонкома"] = 42,
	["Комедія"] = 22,
	["Космос"] = 50,
	["Махо-шьоджьо"] = 11,
	["Машини"] = 49,
	["Меха"] = 23,
	["Містика"] = 24,
	["Музика"] = 48,
	["Надприродне"] = 31,
	["Наукова фантастика"] = 25,
	["Омегаверс"] = 64,
	["Пародія"] = 47,
	["Поліція"] = 46,
	["Постапокаліптика"] = 27,
	["Пригоди"] = 28,
	["Психологія"] = 29,
	["Романтика"] = 30,
	["Самураї"] = 45,
	["Сейнен"] = 9,
	["Сентай"] = 6,
	["Спорт"] = 32,
	["Суперсила"] = 43,
	["Трагедія"] = 33,
	["Трилер"] = 34,
	["Фантастика"] = 36,
	["Фентезі"] = 37,
	["Школа"] = 38,
	["Шьоджьо"] = 4,
	["Шьоджьо-ай"] = 60,
	["Шьонен"] = 5,
	["Шьонен-ай"] = 61,
	["Юрі"] = 40,
	["Яой"] = 41
}
MangaInUA.TypeValues = {
	["Манґа"] = "manga",
	["Манхва"] = "manhwa",
	["Маньхва"] = "manhua",
	["Вебманхва"] = "web-manhwa",
	["Вебманьхва"] = "web-manhua",
	["Ваншот"] = "one-shot",
	["Доджінші"] = "dojinshi",
	["Мальопис"] = "malopys"
}
MangaInUA.StatusValues = {
	["Триває"] = "Триває",
	["Завершено"] = "Закінчений",
	["Заморожено"] = "Заморожено",
	["Покинуто"] = "Покинуто",
	["Невідомо"] = "Невідомо"
}
MangaInUA.AgeValues = {
	["Без обмежень"] = "0",
	["12+"] = "12",
	["16+"] = "16",
	["18+"] = "18"
}
MangaInUA.SortValues = {
	["Популярні за місяць"] = "pop",
	["Популярні за тиждень"] = "week",
	["Нещодавно оновлені"] = "new",
	["За оцінкою"] = "rate",
	["Найбільше розділів"] = "ch",
	["За назвою (А–Я)"] = "name",
	["Рік: новіші"] = "year",
	["Рік: старіші"] = "old",
	["Найбільше коментарів"] = "comm",
	["Найбільше переглядів"] = "views"
}
MangaInUA.YearValues = {
	["З 2020"] = { y1 = "2020" },
	["2010–2019"] = { y1 = "2010", y2 = "2019" },
	["2000–2009"] = { y1 = "2000", y2 = "2009" },
	["До 2000"] = { y2 = "1999" }
}
MangaInUA.ChapterValues = {
	["1–20"] = { c1 = "0.5", c2 = "20" },
	["21–50"] = { c1 = "20.1", c2 = "50" },
	["51–100"] = { c1 = "50.1", c2 = "100" },
	["Понад 100"] = { c1 = "100.1" }
}
MangaInUA.Filters = {
	{
		Name = "Жанри",
		Type = "checkcross",
		Tags = {
			"Божевілля",
			"Бойовик",
			"Бойові мистецтва",
			"Буденність",
			"Вампіри",
			"Гарем",
			"Демони",
			"Детектив",
			"Джьосей",
			"Для дітей",
			"Доджінші",
			"Драма",
			"Еччі",
			"Жахи",
			"Зміна статі",
			"Ігри",
			"Ісекай",
			"Історія",
			"Іяшікей",
			"Йонкома",
			"Комедія",
			"Космос",
			"Махо-шьоджьо",
			"Машини",
			"Меха",
			"Містика",
			"Музика",
			"Надприродне",
			"Наукова фантастика",
			"Омегаверс",
			"Пародія",
			"Поліція",
			"Постапокаліптика",
			"Пригоди",
			"Психологія",
			"Романтика",
			"Самураї",
			"Сейнен",
			"Сентай",
			"Спорт",
			"Суперсила",
			"Трагедія",
			"Трилер",
			"Фантастика",
			"Фентезі",
			"Школа",
			"Шьоджьо",
			"Шьоджьо-ай",
			"Шьонен",
			"Шьонен-ай",
			"Юрі",
			"Яой"
		}
	},
	{
		Name = "Тип",
		Type = "check",
		Tags = {
			"Манґа",
			"Манхва",
			"Маньхва",
			"Вебманхва",
			"Вебманьхва",
			"Ваншот",
			"Доджінші",
			"Мальопис"
		}
	},
	{
		Name = "Статус",
		Type = "check",
		Tags = {
			"Триває",
			"Завершено",
			"Заморожено",
			"Покинуто",
			"Невідомо"
		}
	},
	{
		Name = "Вік",
		Type = "radio",
		Default = "Будь-який",
		Tags = {
			"Будь-який",
			"Без обмежень",
			"12+",
			"16+",
			"18+"
		}
	},
	{
		Name = "Рік",
		Type = "radio",
		Default = "Будь-який",
		Tags = {
			"Будь-який",
			"З 2020",
			"2010–2019",
			"2000–2009",
			"До 2000"
		}
	},
	{
		Name = "Кількість розділів",
		Type = "radio",
		Default = "Будь-яка",
		Tags = {
			"Будь-яка",
			"1–20",
			"21–50",
			"51–100",
			"Понад 100"
		}
	},
	{
		Name = "Сортування",
		Type = "radio",
		Default = "Популярні за місяць",
		Tags = {
			"Популярні за місяць",
			"Популярні за тиждень",
			"Нещодавно оновлені",
			"За оцінкою",
			"Найбільше розділів",
			"За назвою (А–Я)",
			"Рік: новіші",
			"Рік: старіші",
			"Найбільше коментарів",
			"Найбільше переглядів"
		}
	}
}

local function stringify(string)
	return string:gsub(
		"&#([^;]-);",
		function(a)
			local number = tonumber("0" .. a) or tonumber(a)
			return number and u8c(number) or "&#" .. a .. ";"
		end
	):gsub(
		"&([^;]-);",
		function(a)
			return HTML_entities and HTML_entities[a] and u8c(HTML_entities[a]) or "&" .. a .. ";"
		end
	)
end

local function urlencode(str)
	return str:gsub(
		"([^%w%-%._~])",
		function(c)
			return string.format("%%%02X", string.byte(c))
		end
	)
end

local function json_unescape(str)
	str = str:gsub("\\u(%x%x%x%x)", function(h)
		return u8c(tonumber(h, 16))
	end)
	return str:gsub('\\"', '"'):gsub("\\/", "/"):gsub("\\\\", "\\")
end

local function downloadContent(link)
	local f = {}
	local task
	if type(link) == "table" then
		task = link
	else
		task = { Link = link }
	end
	task.Type = "StringRequest"
	task.Table = f
	task.Index = "text"
	task.Header1 = task.Header1 or ("Referer: " .. MangaInUA.Link)
	task.Header2 = task.Header2 or "X-Requested-With: XMLHttpRequest"
	Threads.insertTask(f, task)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

local function getMangaFromApi(link, dt)
	local content = downloadContent(link)
	dt.NoPages = true
	local page, pages = content:match('"page":(%d+),"pages":(%d+)')
	local added = 0
	for Name, _, _, _, _, _, _, ImageLink, Link in content:gmatch(
		'{"id":%d+,"name":"(.-)","alt":"(.-)","type":"(.-)","year":"(.-)","ch":"(.-)","rate":"(.-)","adult":%a+,"st":"(.-)","img":"(.-)","url":"(.-)"}'
	) do
		if Link and ImageLink then
			if ImageLink:match("^https?://") == nil then
				ImageLink = MangaInUA.Link .. ImageLink
			end
			dt[#dt + 1] = CreateManga(
				stringify(json_unescape(Name)),
				Link,
				ImageLink:gsub("%%", "%%%%"),
				MangaInUA.ID,
				Link
			)
			added = added + 1
			if added % 20 == 0 then
				coroutine.yield(false)
			end
		end
	end
	if page and pages then
		dt.NoPages = tonumber(page) >= tonumber(pages)
	elseif #dt > 0 then
		dt.NoPages = false
	end
end

function MangaInUA:getPopularManga(page, dt)
	getMangaFromApi(
		self.Link .. "/engine/ajax/mgsearch.php?mode=catalog&sort=pop&page=" .. page .. "&per=36",
		dt
	)
end

function MangaInUA:getLatestManga(page, dt)
	getMangaFromApi(
		self.Link .. "/engine/ajax/mgsearch.php?mode=catalog&sort=new&page=" .. page .. "&per=36",
		dt
	)
end

local function addListParam(params, key, values, selected)
	if type(selected) ~= "table" or #selected == 0 then
		return
	end
	local list = {}
	for i = 1, #selected do
		local value = values[selected[i]]
		if value then
			list[#list + 1] = tostring(value)
		end
	end
	if #list > 0 then
		params[#params + 1] = key .. "=" .. urlencode(table.concat(list, ","))
	end
end

function MangaInUA:searchManga(search, page, dt, filters)
	filters = filters or {}
	local sort = self.SortValues[filters["Сортування"]] or "pop"
	local params = {
		"mode=catalog",
		"sort=" .. urlencode(sort),
		"page=" .. page,
		"per=36"
	}
	local genres = filters["Жанри"]
	if type(genres) == "table" then
		addListParam(params, "g", self.GenreValues, genres.include)
		addListParam(params, "xg", self.GenreValues, genres.exclude)
	end
	addListParam(params, "type", self.TypeValues, filters["Тип"])
	addListParam(params, "st", self.StatusValues, filters["Статус"])
	local age = self.AgeValues[filters["Вік"]]
	if age then
		params[#params + 1] = "age=" .. urlencode(age)
	end
	local year = self.YearValues[filters["Рік"]]
	if year then
		if year.y1 then
			params[#params + 1] = "y1=" .. urlencode(year.y1)
		end
		if year.y2 then
			params[#params + 1] = "y2=" .. urlencode(year.y2)
		end
	end
	local chapters = self.ChapterValues[filters["Кількість розділів"]]
	if chapters then
		if chapters.c1 then
			params[#params + 1] = "c1=" .. urlencode(chapters.c1)
		end
		if chapters.c2 then
			params[#params + 1] = "c2=" .. urlencode(chapters.c2)
		end
	end
	if search and search ~= "" then
		params[#params + 1] = "q=" .. urlencode(search)
	end
	getMangaFromApi(
		self.Link .. "/engine/ajax/mgsearch.php?" .. table.concat(params, "&"),
		dt
	)
end

function MangaInUA:getChapters(manga, dt)
	local content = downloadContent(manga.Link)
	local description = content:match('<meta property="og:description" content="([^"]*)"')
		or content:match('<meta name="description" content="([^"]*)"')
		or ""
	dt.Description = stringify(description)
	local id = content:match('data%-chapters="(%d+)"')
	if not id then
		id = manga.Link:match("/(%d+)%-[^/]-%.html")
	end
	if not id then
		return
	end
	local response = downloadContent(
		{
			Link = self.Link .. "/engine/ajax/controller.php?mod=mgchapters",
			HttpMethod = POST_METHOD,
			PostData = "news_id=" .. id,
			ContentType = XWWW,
			Header1 = "X-Requested-With: XMLHttpRequest",
			Header2 = "Referer: " .. manga.Link
		}
	)
	for Tom, Num, Name, Link in response:gmatch(
		'{"id":%d+,"tom":"(.-)","num":"(.-)","name":"(.-)","link":"([^"]+)"'
	) do
		local chapterName = json_unescape(Name)
		chapterName = chapterName:gsub("^%s+", ""):gsub("%s+$", "")
		local title = "Розділ " .. Num
		if chapterName ~= "" then
			title = title .. " — " .. chapterName
		end
		dt[#dt + 1] = {
			Name = stringify(title),
			Link = Link,
			Pages = {},
			Manga = manga
		}
		if #dt % 50 == 0 then
			coroutine.yield(false)
		end
	end
end

function MangaInUA:prepareChapter(chapter, dt)
	local content = downloadContent(chapter.Link)
	for Link in content:gmatch('<figure class="rp"[^>]*><img[^>]-%ssrc="([^"]+)"') do
		if Link:match("^https?://") == nil then
			Link = self.Link .. Link
		end
		dt[#dt + 1] = {
			Link = Link:gsub("%%", "%%%%"),
			Header1 = "Referer: " .. chapter.Link
		}
		if #dt % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function MangaInUA:loadChapterPage(link, dt)
	dt.Link = link
end
