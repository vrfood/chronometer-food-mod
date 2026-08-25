--<< ====================================================================== >>--
-- Class Setup                                                                --
--<< ====================================================================== >>--
Chronometer = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0", "AceDB-2.0", "AceConsole-2.0", "AceDebug-2.0", "AceHook-2.1", "CandyBar-2.0", "FuBarPlugin-2.0")
-- embedded libs
local L = AceLibrary("AceLocale-2.2"):new("Chronometer")
local BS = AceLibrary("Babble-Spell-2.2")
local dewdrop = AceLibrary("Dewdrop-2.0")
local waterfall 		= AceLibrary("Waterfall-1.0")
local paint 			= AceLibrary("PaintChips-2.0")
local self 				= Chronometer

Chronometer:RegisterDB("ChronometerDB")

Chronometer.SPELL = 1
Chronometer.EVENT = 2

Chronometer.revision = GetAddOnMetadata("Chronometer", "Version");

Chronometer.dataSetup = {}

-- stuff for FuBar:
Chronometer.hasIcon  = "Interface\\AddOns\\Chronometer\\icon"
Chronometer.defaultPosition = "LEFT"
Chronometer.defaultMinimapPosition = 250
Chronometer.cannotDetachTooltip = true
Chronometer.tooltipHiddenWhenEmpty = true
Chronometer.hideWithoutStandby = true
Chronometer.clickableTooltip = false
Chronometer.hasNoColor = true
--Chronometer.independentProfile = true
--Chronometer.overrideMenu = true

Chronometer.rightclick = false

local defaults = {
	barscale = nil,
	growup = false,
	reverse = false,
	fadeonkill = true,
	fadeonfade = true,
	barposition = {},
	eventposition = {},
	bartex = "default",
	ghost = 0,
	selfbars = true,
	barwidth = nil,
	barheight = nil,
	spacing = 0,
	targetspacing = 80,
	targetvertical = false,
	showtargetheader = true,
	targetheaderclickable = false,
	shortentargetname = false,
	dotmissgrace = 8,
	targetboxbg = false,
	matchpfui = true,
	warnenabled = true,
	warnthreshold = 3,
	separateevents = true,
	iconposition = "LEFT",
	textsize = 10,
	textcolor = "white",
	bgcolor = "teal",
	barcolor = "gray",
	bordercolor = "black",
	bordertex = "None",
	bgalpha = nil,
	text = "$t",
	showIcon = true,
	showText = true,
	uncolored = true,
	onlyself = false,
	disabledSpells = {
		COMMON = {},
		RACIAL = {},
	},
}
	

Chronometer:RegisterDefaults('profile', defaults)

local media = LibStub("LibSharedMedia-3.0")
media:Register("statusbar", "Frost", "Interface\\Addons\\Chronometer\\Textures\\Frost")
media:Register("statusbar", "banto", "Interface\\Addons\\Chronometer\\Textures\\banto")
media:Register("statusbar", "smooth", "Interface\\Addons\\Chronometer\\Textures\\smooth")
media:Register("statusbar", "perl", "Interface\\Addons\\Chronometer\\Textures\\perl")
media:Register("statusbar", "glaze", "Interface\\Addons\\Chronometer\\Textures\\glaze")
media:Register("statusbar",	"cilo", "Interface\\Addons\\Chronometer\\Textures\\cilo")
media:Register("statusbar",	"charcoal", "Interface\\Addons\\Chronometer\\Textures\\Charcoal")
media:Register("statusbar",	"diagonal", "Interface\\Addons\\Chronometer\\Textures\\Diagonal")
media:Register("statusbar",	"fifths", "Interface\\Addons\\Chronometer\\Textures\\Fifths")
media:Register("statusbar",	"smoothv2", "Interface\\Addons\\Chronometer\\Textures\\Smoothv2")
media:Register("statusbar", "Healbot", "Interface\\Addons\\Chronometer\\Textures\\Healbot")
media:Register("statusbar", "LiteStep", "Interface\\Addons\\Chronometer\\Textures\\LiteStep")
media:Register("statusbar", "Rocks", "Interface\\Addons\\Chronometer\\Textures\\Rocks")
media:Register("statusbar", "Runes", "Interface\\Addons\\Chronometer\\Textures\\Runes")
media:Register("statusbar", "Xeon", "Interface\\Addons\\Chronometer\\Textures\\Xeon")

local options
local latins = {I=1, II=2, III=3, IV=4, V=5, VI=6, VII = 7, VIII = 8, IX = 9, X = 10, XI = 11, XII = 12, XIII = 13, XIV = 14} 

--------------------- FOR DEBUG ----------------------------
local join = function (list, separator)
		-- Type check
		if ( not list or type(list) ~= "table" ) then 
			ChatFrame1:AddMessage("Non-table passed to join");
			return;
		end
		if ( separator == nil ) then separator = ""; end
		
		local i;
		local c = "";
		local msg = "";
		local currType;
		for i,v in list do
			if ( tonumber(i) ) then
				currType = type(v);
				if( currType == "string" or currType == "number") then
					msg = msg .. c .. v;
				else
					msg = msg .. c .. "(" .. tostring(v) .. ")";
				end
				c = separator;
			end
		end
		return msg;		
	end
local printc = function(...)
	DEFAULT_CHAT_FRAME:AddMessage(join(arg, ""))
end
local function printTable(table,rowname,level,spacer)
	if ( level == nil ) then level = 1; end
	
	if ( type(rowname) == "nil" ) then rowname = "ROOT"; 
	elseif ( type(rowname) == "string" ) then 
		rowname = "\""..rowname.."\"";
	elseif ( type(rowname) ~= "number" ) then
		rowname = "*"..type(rowname).."*";
	end

	local msg = (spacer or "");	
	
	if ( table == nil ) then 
		printc(msg,"[",rowname,"] := nil "); return 
	end
	if ( type(table) == "table" and level > 0 ) then
		printc (msg,rowname," = { ");
		for k,v in table do
			if v == nil then printc(msg,"[",rowname,"] := nil "); end
			printTable(v,k,level-1,msg.."  ");
		end
		printc(msg,"}");
	elseif (type(table) == "function" ) then 
		printc(msg,"[",rowname,"] => {{FunctionPtr*}}");
	elseif (type(table) == "userdata" ) then 
		printc(msg,"[",rowname,"] => {{UserData}}");
	elseif (type(table) == "boolean" ) then 
		local value = "true";
		if ( not table ) then
			value = "false";
		end
		printc(msg,"[",rowname,"] => ",value);
	else	
		printc(msg,"[",rowname,"] => ",table);
	end
end
LPrintTable = printTable
---------------------------------------------------------------------  ]]

local function convertcolor(color, ...)

	if type(color) == "string" then
		return paint:GetRGBPercent(color)
	elseif type(color) == "table" then
		return color
	else 
		return {color,arg1,arg2}
end

end
					
local fubarOptions = { "detachTooltip", "colorText", "text", "lockTooltip", "position", "minimapAttach", "hide", "icon" }
do
	local function set(field, value)
		self.db.profile[field] = value
	end
	local function get(field)
		return self.db.profile[field]
	end
	
	local function setcolor(field, c1, c2, c3, c4)
		self.db.profile[field] = {c1, c2, c3, c4}
	end
	local function getcolor(field)
		local color = self.db.profile[field]
		local r,g,b,a
		if type(color) == "string" then
			r,g,b,a = paint:GetRGBPercent(color)
		elseif type(color) == "table" then
			r,g,b,a = unpack(color)
		elseif color == nil then
			r,g,b,a = 1, 1, 1, 1
		end		
		return r,g,b,a
	end
	local hcolor = "|cFF77BBFF"
	options = {
		type = "group",
		icon = "Interface\\AddOns\\Chronometer\\icon",
		args = {
			header = {
				type = "header",
				name = hcolor..L["Chronometer Options"].."  |c88888888 v"..Chronometer.revision,
				icon = "Interface\\AddOns\\Chronometer\\icon",
				order = 1,
			}, 
			mspacer = {	type = "header",	order = 3	},
			main = {
				name = hcolor.. L["General"], type = "group", desc = L["General options"], order = 10,
				args = {
					aheader = {type = "header",	name = hcolor..L["General options"], order = 1 },
					
					
					ghost = {name = L["Ghost"], desc = L["Change the amount of time that ghost bars stay up."], type = "range",  order = 30,
						get = get,
						set = set,
						min = 0, max = 30,
						passValue = 'ghost'},
					kill = {
						name = L["Kill"], desc = L["Toggles whether bars disappear when killing things."], type = "toggle",  order = 40,
						get = get,
						set = set,
						passValue = 'fadeonkill'},
					fade = {
						name = L["Fade"], desc = L["Toggles whether bars disappear when spells fade."], type = "toggle",  order = 50,
						get = get,
						set = set,
						passValue = 'fadeonfade'},
					self = {
						name = L["Self"], desc = L["Toggles bars for spell durations on the player."], type = "toggle",  order = 60,
						get = get,
						set = set,
						passValue = 'selfbars'},
					onlyself = {
						name = L["Only self"], desc =  L["Only self"], type = "toggle", order = 70,
						get = get,
						set = set,
						passValue = 'onlyself',
					},
				},
			},
			timers = {
				name = hcolor.. L["Timers"], type = "group", desc = L["Timers visibility options"], order = 20,
				args = {
					aheader = {type = "header",	name = hcolor..L["Timers visibility options"], order = 1 },
					spellt = {
						classpellheader = {type = "header", name = hcolor..L["Class Spell timers"], order = 1},
						name = L["Class Spells"], desc = L["Class Spell timers"], type = "group", order = 20,
						args = {},
					},
					eventt = {
						classeventheader = {type = "header", name = hcolor..L["Class Event timers"], order = 1},
						name = L["Class Events"], desc = L["Class Event timers"], type = "group", order = 30,
						args = {},
					},
			racial = {
						rheader = {type = "header", name = hcolor..L["Race specific timers"], order = 1},
						name = L["Racial"], desc = L["Race specific timers"], type = "group", order = 50,
						args = {},
					},
			common = {
						comheader = {type = "header", name = hcolor..L["Common timers"], order = 1},
						name = L["Common"], desc = L["Common timers (trinkets, potions, etc.)"], type = "group", order = 70,
						args = {},
					},
				},
					},
						
			bar = {
				name = hcolor.. L["Bar"], desc=L["CandyBar options"], type = "group", order = 50,
				args = {
					test = {name = L["Test"], desc = L["Runs test bars."], type = "execute", func = "RunTest", order = 10,},
					anchor = {name = L["Anchor"], desc = L["Shows the dragable anchor."], type = "execute", func = "ToggleAnchor", order = 5, } ,
					texture = {
						name = L["Bar Texture"], desc = L["Changes the texture of the timer bars."], type = "text", order = 20,
						get = get,
						set = set,
						validate = media:List('statusbar'),
						passValue = 'bartex',
					},
					color = {
						name = L["Bar Color"], desc=L["Set the default bar color."], type = 'color',order = 30,
						get = getcolor,
						set = setcolor,
						--validate = colors,
						passValue = 'barcolor',
					},
					bgcolor = {
						name = L["Background Color"], desc=L["Set the bar background color."], type = 'color',order = 40,
						get = getcolor,
						set = setcolor,
						--validate = colors,
						passValue = 'bgcolor',
					},
					bgalpha = {
						name = L["Background Alpha"],desc = L["Alpha value of the bar background."],type = "range",order = 50,
						get = get,
						set = set,
						min = 0.0, max = 1.0,
						passValue = 'bgalpha',
					},
					
					bordercolor = {
						name = "Border Color", desc="Set the border's color.", type = 'color',order = 60,
						get = getcolor,
						set = setcolor,
						--validate = colors,
						passValue = 'bordercolor',
					},
					bordertex = {
						name = "Border Texture", desc = "Changes the texture of the border of bars.", type = "text", order = 70,
						get = get,
						set = set,
						validate = media:List('border'),
						passValue = 'bordertex',
					},
					
					height = {
						name = L["Bar Height"], desc=L["Set the bar height."], type = "range",order = 90,
						get = get,
						set = set,
						min = 8, max = 30, step = 1,
						passValue = 'barheight',
					},
					width = {
						name = L["Bar Width"], desc=L["Set the bar width."], type = "range",order = 100,
						get = get,
						set = set,
						min = 50, max = 300, step = 1,
						passValue = 'barwidth',
					},
					scale = {
						name = L["Bar Scale"], desc=L["Set the bar scale."], type = "range",order = 103,
						get = get,
						set = set,
						min = 0.5, max = 1.5,
						passValue = 'barscale',
					},
					spacing = {
						name = L["Bar Vertical Spacing"], desc=L["Set the bar vertical spacing."], type = "range",order = 105,
						get = get,
						set = set,
						min = 0, max = 15, step = 1,
						passValue = 'spacing',
					},
					iconposition = {
						name = L["Icon Position"], desc = L["Changes icon position."], type = "text", order = 107,
						get = get,
						set = set,
						validate = { "LEFT", "RIGHT"},
						passValue = 'iconposition',
					},
					growth = {
						name = L["Bar Growth"], desc=L["Toggles bar growing up or downwards."], type = "toggle",order = 110,
						get = function () return self.db.profile.growup end,
						set = function (v) self.db.profile.growup = v
						self:SetCandyBarGroupGrowth("Chronometer", self.db.profile.growup) end,
					},
					reverse = {
						name = L["Reverse"], desc = L["Toggles if bars are reversed (fill up instead of emptying)."], type = "toggle",order = 120,
						get = get,
						set = set,
						passValue = 'reverse',
					},
					warnenabled = {
						name = L["Expiring Soon Warning"], desc = L["Change a bar's color when it has little time left, so an expiring dot catches your eye across several boxes at once."], type = "toggle", order = 125,
						get = get,
						set = set,
						passValue = 'warnenabled',
					},
					warnthreshold = {
						name = L["Warning Threshold"], desc = L["How many seconds of remaining time trigger the expiring-soon warning color."], type = "range", order = 126,
						get = get,
						set = set,
						min = 1, max = 10, step = 0.5,
						passValue = 'warnthreshold',
					},
					text = {
						name = L["Bar Text"], desc=L["Sets the text to be displayed on the bar."], type = "text",order = 130,
						usage = L["Use $s for spell name and $t for the target's name."],
						get = get,
						set = set,
						passValue = 'text',
					},
					textcolor = {
						name = L["Text Color"], desc=L["Set the bar text color."], type = "color",order = 140,
						get = getcolor,
						set = setcolor,
						--validate = colors,
						passValue = 'textcolor',
				},
					textsize = {
						name = L["Text Size"], desc = L["Set the bar text size."], type = "range",order = 150,
						get = get,
						set = set,
						min = 8, max = 20, step = 0.5,
						passValue = 'textsize',
			},
			
		},
			},
			targets = {
				name = hcolor.. L["foodmod options"], desc = L["Additional Chronometer options"], type = "group", order = 55,
				args = {
					theader = {type = "header", name = hcolor..L["Additional Chronometer options"], order = 1 },
					targetspacing = {
						name = L["Target Box Spacing"], desc = L["Set the horizontal distance between per-target boxes."], type = "range",order = 10,
						get = get,
						set = set,
						min = 0, max = 200, step = 5,
						passValue = 'targetspacing',
					},
					targetvertical = {
						name = L["Stack Vertically"], desc = L["Stack per-target boxes vertically instead of side by side."], type = "toggle", order = 20,
						get = get,
						set = set,
						passValue = 'targetvertical',
					},
					showtargetheader = {
						name = L["Show Target In Box Header"], desc = L["When on, the target's name is shown above each box and bars just show the spell name. When off, no name is shown above the box and the bar text shows the target's name instead (the way Chronometer displayed bars before per-target boxes)."], type = "toggle", order = 30,
						get = get,
						set = set,
						passValue = 'showtargetheader',
					},
					targetheaderclickable = {
						name = L["Clickable Target Header"], desc = L["When on (and the target's name is shown in the box header), clicking that name targets the exact unit via Nampower. Requires Show Target In Box Header."], type = "toggle", order = 40,
						get = get,
						set = set,
						passValue = 'targetheaderclickable',
					},
					shortentargetname = {
						name = L["Shorten Target Names"], desc = L["Shorten long target names in the box header to just the first word plus the first letter of the second word (e.g. \"Reanimated Corpse\" becomes \"Reanimated C.\")."], type = "toggle", order = 50,
						get = get,
						set = set,
						passValue = 'shortentargetname',
					},
					dotmissgrace = {
						name = L["DoT Clear Grace (Polls)"], desc = L["How many consecutive ~1 second polls a tracked dot can be missing from the target's aura list before its bar is cleared early. Nampower's aura data can briefly drop a still-active dot for a few polls in a row even while the target is fully visible, so this needs enough headroom to ride that out. Higher values give more protection against a bar wrongly disappearing, at the cost of a longer delay before a truly dispelled or overwritten dot's bar clears. A naturally-expiring dot's bar disappears on its own regardless of this setting."], type = "range", order = 60,
						get = get,
						set = set,
						min = 2, max = 20, step = 1,
						passValue = 'dotmissgrace',
					},
					targetboxbg = {
						name = L["Box Background"], desc = L["Show a background behind each per-target box's header."], type = "toggle", order = 70,
						get = get,
						set = set,
						passValue = 'targetboxbg',
					},
					matchpfui = {
						name = L["Match pfUI Style"], desc = L["When pfUI is loaded, skin Chronometer's draggable anchor, Nampower debug log window, and target box backgrounds to match pfUI's flat look instead of the default Blizzard style. The anchor and debug window pick up a change to this on the next UI reload; target box backgrounds update live."], type = "toggle", order = 90,
						get = get,
						set = set,
						passValue = 'matchpfui',
					},
					separateevents = {
						name = L["Separate Event Bars"], desc = L["Show self-buff/proc bars (e.g. Shadow Trance, racials like Blood Fury) in their own movable box instead of mixed in with the main bar group."], type = "toggle", order = 100,
						get = get,
						set = set,
						passValue = 'separateevents',
					},
					eventanchor = {
						name = L["Event Anchor"], desc = L["Shows the draggable anchor for the separate event bars box."], type = "execute", func = "ToggleEventAnchor", order = 110,
					},
				},
			},
			fubar = { 
				type = "group", name = L["Fubar plugin"], desc = L["Fubar plugin options."], order=-15,
				args = {}
			},
		},
	}


end
--Code by Grayhoof (SCT)
local function CloneTable(t)				-- return a copy of the table t
	local new = {};					-- create a new table
	local i, v = next(t, nil);		-- i is an index of t, v = t[i]
	while i do
		if type(v)=="table" then 
			v=CloneTable(v);
		end 
		new[i] = v;
		i, v = next(t, i);			-- get next index
	end
	return new;
end

local function moveChild(source, dest, name)
	--dest[name] = CloneTable( source[name])
	source[name].hidden = true
end
function moveFubarOptions(source)
	source.fubar = { type = "group", name = "Fubar plugin options", desc = "Fubar plugin options.", args = {}}
	for k,v in fubarOptions do
		source[v].hidden = true
		--printc(v)
	--	printTable(source[v],"source['"..v.."']", 3)
		--moveChild(source,source.fubar.args,v)
	end
end



function Chronometer:OnInitialize()

	
	self.spellcache = AceLibrary("SpellCache-1.0")
	self.parser = ParserLib:GetInstance("1.1")
	self.gratuity = AceLibrary("Gratuity-2.0")

	paint:RegisterColor("gray", 0.5,0.5,0.5)
	paint:RegisterColor("forest", 0.0,0.5,0.0)
	paint:RegisterColor("maroon", 0.5,0.0,0.0)
	paint:RegisterColor("navy", 0.0,0.0,0.5)
	paint:RegisterColor("olive", 0.5,0.5,0.0)
	paint:RegisterColor("purple", 0.5,0.0,0.5)
	paint:RegisterColor("teal", 0.0,0.5,0.5)

	local colors = {"white", "black", "blue", "magenta", "cyan", "green", "yellow", "orange", "red", "gray", "forest", "maroon", "navy", "olive", "purple", "teal"}

	self.COLOR_MAP = {
		[0]="olive",[1]="teal",[2]="purple",[3]="forest",
	}

	self.textures = {
		["default"] = nil,
		["banto"] = "Interface\\Addons\\Chronometer\\Textures\\banto",
		["smooth"] = "Interface\\Addons\\Chronometer\\Textures\\smooth",
		["perl"] = "Interface\\Addons\\Chronometer\\Textures\\perl",
		["glaze"] = "Interface\\Addons\\Chronometer\\Textures\\glaze",
		["cilo"] = "Interface\\Addons\\Chronometer\\Textures\\cilo",
		["charcoal"] = "Interface\\Addons\\Chronometer\\Textures\\Charcoal",
		["diagonal"] = "Interface\\Addons\\Chronometer\\Textures\\Diagonal",
		["fifths"] = "Interface\\Addons\\Chronometer\\Textures\\Fifths",
		["smoothv2"] = "Interface\\Addons\\Chronometer\\Textures\\Smoothv2",
	}
	
	

--[[
	options.args.config = {
		name = L["Config"], desc=L["Show GUI Configuration Menu"], type = "execute", guiHidden = true,
		func =  function()
		dewdrop:Open(UIParent, 'children', function() dewdrop:FeedAceOptionsTable(options) end,'cursorX', true, 'cursorY', true) end,
	}
]]
--	options.args.test = { type="group", name = "test", desc = " ", args = {}}
--	
	local t = AceLibrary("AceDB-2.0"):GetAceOptionsDataTable(Chronometer)
	
--	printTable(t,"t",3)
	
	for k,v in pairs(t) do
		if options.args[k] == nil then
			if k == "profile" then 
				options.args["aprofile"] = v  
			else
				options.args[k] = v
			end
		end
	end
	
	for k in t do t[k] = nil end
	table.setn(t,0)
	
	t = AceLibrary("FuBarPlugin-2.0"):GetAceOptionsDataTable(Chronometer)
	for k,v in pairs(t) do
		if not options.args.fubar.args[k] then	options.args.fubar.args[k] = v	end
	end

	-- NOTE: waterfall:Register(...) intentionally happens in OnEnable, not
	-- here -- see the comment there for why.

	Chronometer:RegisterChatCommand({'/chron', '/chronometer'}, function()
		waterfall:Open('Chronometer')
	end)
	
	self.OnClick = function() waterfall:Open('Chronometer') end
	self.OnMenuRequest = options
		
	Chronometer:RegisterChatCommand({'/chroncl'}, options)
	
	self.OnMenuRequest.args.lockTooltip.hidden = true
	self.OnMenuRequest.args.detachTooltip.hidden = true
	if not FuBar then
		self.OnMenuRequest.args.hide.guiName = "Hide minimap icon"
		self.OnMenuRequest.args.hide.desc = "Hide minimap icon"
	end

	-- create the anchor frame
	self.anchor = self:CreateAnchor(L["Chronometer"], 0,1,0)

	self:RegisterCandyBarGroup("Chronometer")
	self:SetCandyBarGroupPoint("Chronometer", "TOP", self.anchor, "BOTTOM", 0, 0)	
	self:SetCandyBarGroupGrowth("Chronometer", self.db.profile.growup)

	-- Separate anchor/group for self-buff "event" bars (procs and racials
	-- like Shadow Trance or Blood Fury -- anything with target == "none")
	-- so they can be moved independently of target-related bars instead of
	-- always sharing the main bar group. See StartTimer's group selection
	-- and the "Separate Event Bars" option.
	self.eventAnchor = self:CreateAnchor(L["Chronometer Events"], 0,1,1, "eventposition")

	self:RegisterCandyBarGroup("ChronometerEvents")
	self:SetCandyBarGroupPoint("ChronometerEvents", "TOP", self.eventAnchor, "BOTTOM", 0, 0)
	self:SetCandyBarGroupGrowth("ChronometerEvents", self.db.profile.growup)
	if self.db.profile.spacing then self:SetCandyBarGroupVerticalSpacing("ChronometerEvents", self.db.profile.spacing) end

	dewdrop:InjectAceOptionsTable(self, self.OnMenuRequest)
	--AceLibrary("AceConsole-2.0"):InjectAceOptionsTable(Chronometer, Chronometer.OnMenuRequest)
	--'treeType', "SECTIONS") 
	
	self.options = nil
end

function Chronometer:OnEnable()
	
	
	for k,v in fubarOptions do
--		printc(v)
		if self.OnMenuRequest.args[v] then 
			self.OnMenuRequest.args[v].hidden = true
		else
--			printc("  ->nil")
		end
	end
--	AceLibrary("AceConsole-2.0"):InjectAceOptionsTable(Chronometer, Chronometer.OnMenuRequest.args.fubar)
	
	
	self.groups = {}
	self.timers = {}
	self.bars = {}
	for i = 1, 20 do self.bars[i] = {} end

	-- Periodically checks every active bar's remaining time and recolors it
	-- once it drops under the configured threshold, so an expiring dot
	-- catches your eye even across several boxes at once. Runs unconditionally;
	-- CheckExpireWarnings itself bails immediately if the option is off, so
	-- toggling it doesn't need to re-register this timer.
	self:ScheduleRepeatingEvent("ChronometerExpireWarn", self.CheckExpireWarnings, 0.25, self)

	for k, v in self.dataSetup do
		v(self)
	end

	-- On-Kill handling (should disable these when we turn off fadeonkill)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_COMBAT_FRIENDLY_DEATH", function (event, info) self:COMBAT_DEATH(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_COMBAT_HOSTILE_DEATH",  function (event, info) self:COMBAT_DEATH(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_COMBAT_XP_GAIN",        function (event, info) self:COMBAT_DEATH(event, info) end)	

	-- Spell fade handling (should be disabled when we turn off fadeonfade)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_AURA_GONE_SELF",  function (event, info) self:SPELL_FADE(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_AURA_GONE_OTHER", function (event, info) self:SPELL_FADE(event, info) end)

	-- Buff/Debuff gain handling
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE",       function (event, info) self:SPELL_PERIODIC(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS",        function (event, info) self:SPELL_PERIODIC(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_BUFFS",   function (event, info) self:SPELL_PERIODIC(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE",  function (event, info) self:SPELL_PERIODIC(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS",            function (event, info) self:SPELL_PERIODIC(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE",           function (event, info) self:SPELL_PERIODIC(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS",  function (event, info) self:SPELL_PERIODIC(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", function (event, info) self:SPELL_PERIODIC(event, info) end)

	-- Refresh-on-melee hit/crit handling
	local enableRoM = false
	for n, t in pairs(self.timers[self.SPELL]) do
		if t.x.rom or t.x.romc then
			enableRoM = true
			break
		end
	end
	if not enableRom then
		for n, t in pairs(self.timers[self.EVENT]) do
			if t.x.rom or t.x.romc then
				enableRoM = true
				break
			end
		end
	end
	if enableRoM then
		self.parser:RegisterEvent("Chronometer", "CHAT_MSG_COMBAT_SELF_HITS", function (event, info) self:SELF_HITS(event, info) end)
		self.parser:RegisterEvent("Chronometer", "CHAT_MSG_COMBAT_SELF_HITS", function (event, info) self:SELF_CRITS(event, info) end)
	end

	-- Spellcast handling
	self.captive    = {}
	self.active     = {}
	self:Hook("UseAction")
	self:Hook("CastSpell")
	self:Hook("CastSpellByName")
	self:Hook("SpellTargetUnit")
	self:Hook("TargetUnit")
	self:Hook("SpellStopTargeting")
	self:Hook("SpellStopCasting")
	self:HookScript(WorldFrame, "OnMouseDown")
	self:RegisterEvent("SPELLCAST_INTERRUPTED")
	self:RegisterEvent("SPELLCAST_START")
	self:RegisterEvent("SPELLCAST_STOP")
	self:RegisterEvent("PLAYER_DEAD")
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_SELF_DAMAGE", function(event, info) self:SELF_DAMAGE(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_DAMAGESHIELDS_ON_SELF", function(event, info) self:SELF_DAMAGE(event, info) end)
	self.parser:RegisterEvent("Chronometer", "CHAT_MSG_SPELL_FAILED_LOCALPLAYER", function(event, info) self:SPELL_FAILED(event, info) end)

	self:InitNampowerTracking()
	SLASH_CHRONONPDEBUG1 = "/npdebug"
	SlashCmdList["CHRONONPDEBUG"] = function()
		Chronometer_NPDebug = not Chronometer_NPDebug
		self:NPLog("Chronometer Nampower debug: "..(Chronometer_NPDebug and "ON" or "OFF"))
	end
	SLASH_CHRONONPDEBUGDUMP1 = "/npdebugdump"
	SlashCmdList["CHRONONPDEBUGDUMP"] = function()
		self:ShowNPDebugLog()
	end

	
	-- Fill options with timers
	local _, class = UnitClass("player")
	if self.db.profile.disabledSpells[class] == nil then
		self.db.profile.disabledSpells[class] = {}
	end

	-- Shared get/set (matching every other working checkbox's pattern:
	-- named functions + passValue) instead of a fresh anonymous closure per
	-- spell. Rebuilt this way because the previous per-iteration-closure
	-- version stopped responding to clicks (visible but inert) for reasons
	-- that weren't pinned down further -- this sidesteps the issue by using
	-- the exact same calling convention every other working checkbox in the
	-- addon already uses. The passValue string packs both pieces of context
	-- this needs (which disabledSpells sub-table, and which spell/event
	-- name) separated by a control character that can't appear in a spell
	-- name.
	local function GetTimerToggle(field)
		local disabled_grp, timer_name = string.match(field, "^(.-)\1(.*)$")
		return self.db.profile.disabledSpells[disabled_grp][timer_name]==nil and true or false
	end
	local function SetTimerToggle(field, value)
		local disabled_grp, timer_name = string.match(field, "^(.-)\1(.*)$")
		self.db.profile.disabledSpells[disabled_grp][timer_name] = value==false and {} or nil
	end

	for k,v in pairs(self.timers) do
		local timer_type = k == 1 and "spellt" or "eventt"
		for k1, v1 in pairs(v) do
			local timer_grp, disabled_grp
			if v1.x.cl == "COMMON" then
				timer_grp = "common"
				disabled_grp = "COMMON"
			elseif v1.x.cl == "RACIAL" then
				timer_grp = "racial"
				disabled_grp = "RACIAL"
			else
				timer_grp = "class"
				disabled_grp = class
			end
			local timer_name = k1
			local section_name = string.gsub(timer_name,"(%s+)","_")
			local timer_toggle = {
				name = timer_name, type = "toggle", desc = timer_name,
				get = GetTimerToggle,
				set = SetTimerToggle,
				passValue = disabled_grp.."\1"..timer_name,
			}
			if timer_grp == "class" then
				options.args.timers.args[timer_type].args[section_name] = timer_toggle
			else
				options.args.timers.args[timer_grp].args[section_name] = timer_toggle
			end
		end
	end

	-- Registered here rather than in OnInitialize: at that point the Timers
	-- tab's checkbox entries above don't exist yet (self.timers is only
	-- populated by dataSetup earlier in THIS function), so Waterfall would
	-- perform its very first binding against an empty Timers tab and only
	-- see the real checkboxes later via direct table mutation. Registering
	-- only now, once the tree is actually complete, avoids Waterfall ever
	-- seeing (and potentially caching widget state against) that empty
	-- intermediate structure.
	waterfall:Register('Chronometer', 'aceOptions', options, 'title','Chronometer Options','colorR', 0.5, 'colorG', 0.8, 'colorB', 0.5,
	'treeLevels', 3)
end

function Chronometer:OnDisable()
	self:CancelScheduledEvent("ChronometerExpireWarn")
	if self.bars then
		for i = 1, 20 do
			if self.bars[i].id then
				self:StopCandyBar(self.bars[i].id)
			end
		end
		self.bars = nil
	end
	if self.timers then self.timers = nil end
	if self.groups then self.groups = nil end

	-- Spell cast veriables
	if self.captive    then self.captive    = nil end
	if self.active     then self.active     = nil end

	self.parser:UnregisterAllEvents("Chronometer")
	self:UnregisterAllEvents()
	self:UnhookAll()
end

function Chronometer:RunTest()
	for i = 1, 5 do
		local name = L["Test"]..i
		local target = L["Test"]
		local rank = 1
		local id, slot = name.."-"..target
		for i = 20, 1, -1 do
			if self.bars[i].id == id then
				self:SetCandyBarFade(id, 0, false)
				self:StopCandyBar(self.bars[i].id)
				self:ReallyStopBar(self.bars[i].id)
				break
			end
		end
		for i = 1, 20 do if not self.bars[i].id then slot = i; break end end

		self.bars[slot].id     = id
		self.bars[slot].timer  = timer
		self.bars[slot].name   = name
		self.bars[slot].rank   = rank
		self.bars[slot].target = target
		self.bars[slot].group  = nil

		local duration = math.random() * 8.0 + 2.0
		self.bars[slot].expireTime = GetTime() + duration
		self.bars[slot].warned = false
		local text = target == "none" and name or self.db.profile.text
		text = gsub(text, "%t", target)
		text = gsub(text, "%s", name)
		local icon = "Interface\\Icons\\Spell_Shadow_ManaBurn"
		local color = convertcolor(self.db.profile.barcolor)

		self:RegisterCandyBar(id, duration, text, icon, color[1], color[2], color[3], 1,0,0)
		self:RegisterCandyBarWithGroup(id, "Chronometer")
		if self.db.profile.barscale then self:SetCandyBarScale(id, self.db.profile.barscale) end
		if self.db.profile.barwidth then self:SetCandyBarWidth(id, self.db.profile.barwidth) end
		if self.db.profile.barheight then self:SetCandyBarHeight(id, self.db.profile.barheight) end
		if self.db.profile.iconposition then self:SetCandyBarIconPosition(id,self.db.profile.iconposition) end
		if self.db.profile.spacing then self:SetCandyBarGroupVerticalSpacing("Chronometer", self.db.profile.spacing) end
		if self.db.profile.textsize then self:SetCandyBarFontSize(id, self.db.profile.textsize) end
		if self.db.profile.bartex then self:SetCandyBarTexture(id, media:Fetch('statusbar', self.db.profile.bartex)) end
		if self.db.profile.textcolor then local c = convertcolor(self.db.profile.textcolor); self:SetCandyBarTextColor(id, c[1], c[2], c[3] ) end
		if self.db.profile.bgcolor then local c = convertcolor(self.db.profile.bgcolor); self:SetCandyBarBackgroundColor(id, c[1], c[2], c[3] , self.db.profile.bgalpha) end
		if self.db.profile.bordercolor then local c = convertcolor(self.db.profile.bordercolor); self:SetCandyBarBorderColor(id, c[1], c[2], c[3] ) end
		if self.db.profile.bordertex then self:SetCandyBarBorderTexture(id, media:Fetch('border', self.db.profile.bordertex)) end
		if self.db.profile.ghost then self:SetCandyBarFade(id, self.db.profile.ghost, true) end
		self:SetCandyBarCompletion(id, self.StopBar, self, id)
		self:SetCandyBarReversed(id, self.db.profile.reverse)
		self:SetCandyBarOnClick(id, function (...) self:CandyOnClick(unpack(arg)) end)
		self:StartCandyBar(id, true)
	end
end

--<< ====================================================================== >>--
-- Timer Processing                                                           --
--<< ====================================================================== >>--
function Chronometer:AddGroup(id, forall, color)
	if color then
		self.groups[id] = { fa=forall, cr=color }
	else
		self.groups[id] = { fa=forall }
	end
end

function Chronometer:AddTimer(kind, name, duration, targeted, isgain, selforselect, extra)
	if not self.timers[kind]       then self.timers[kind] = {}       end
	if not self.timers[kind][name] then self.timers[kind][name] = {} end
	if not extra then extra = {} end
	targeted = (targeted > 0 ) and 1 or nil
	isgain = (isgain > 0 ) and 1 or nil
	selforselect = (selforselect > 0 ) and 1 or nil
	if not extra.cr then
		if extra.gr and self.groups[extra.gr].cr then extra.cr = self.groups[extra.gr].cr
		else
			local ccode = (targeted and 2 or 0) + (isgain and 1 or 0)
			extra.cr = self.COLOR_MAP[ccode]
		end
	end
	self.timers[kind][name] = { d=duration, k={t=targeted,g=isgain,s=selforselect}, x=extra }
end

function Chronometer:StartTimer(timer, name, target, rank, durmod, explicitDuration, explicitGuid, explicitIcon, explicitGroup)
	-- check if spell is disabled
	local _, class = UnitClass("player")
	local timer_class = timer.x.cl == nil and class or timer.x.cl
	if self.db.profile.disabledSpells[timer_class][name]~=nil then
		if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r StartTimer bail: spell disabled in options ("..tostring(name).." / class="..tostring(timer_class)..")") end
		return
	end
		-- check if spell is disabled
	if not target then target = "none" end
	if not rank then rank = timer.r or 0 end
	if not durmod then durmod = 0 end
	-- CleanGroup is a client-side GUESS (kills other bars in the same mutual-
	-- exclusion group on this target, e.g. "only one curse at a time") made
	-- with no server confirmation. For spells Nampower now tracks directly we
	-- get real BUFF/DEBUFF_REMOVED events instead, so skip the guess -- it can
	-- wrongly kill a bar for an aura that's actually still active server-side
	-- (e.g. two curses that, on this ruleset/talent combo, really do coexist).
	-- explicitDuration is only ever set by the Nampower path, so it doubles as
	-- the signal here.
	if timer.x.gr and not explicitDuration then self:CleanGroup(timer.x.gr, target) end
	if timer.d == 0 and not explicitDuration then
		if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r StartTimer bail: timer.d==0 and no explicitDuration ("..tostring(name)..")") end
		return
	end
	if (not self.db.profile.selfbars) and (target == UnitName("player") or (target == "none" and timer.k.g)) then
		if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r StartTimer bail: selfbars option ("..tostring(name).." target="..tostring(target)..")") end
		return
	end
	if (self.db.profile.onlyself) and (timer.k.t ~= nil and target ~= UnitName("player")) then
		if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r StartTimer bail: onlyself option ("..tostring(name).." target="..tostring(target)..")") end
		return
	end
	if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r StartTimer proceeding, creating bar ("..tostring(name).." target="..tostring(target)..")") end

	-- For Nampower-tracked bars we have the target's real GUID, so qualify
	-- the id by that instead of by name. Using the target's NAME here (as
	-- the legacy, non-Nampower path still does below) means two different
	-- mobs sharing a name -- very common for trash packs, e.g. two
	-- "Shardtooth Mauler"s -- would compute the exact same id. Dotting the
	-- second one would then make StartTimer think a bar with that id
	-- "already exists" (the first mob's bar) and tear it down before
	-- creating the new one, incorrectly killing the first mob's still-alive,
	-- still-dotted bar and releasing its target box.
	local id, slot
	if explicitGuid then
		id = name.."-"..explicitGuid
	else
		id = name.."-"..target
	end
	for i = 20, 1, -1 do
		if self.bars[i].id == id then
			self:SetCandyBarFade(id, 0, false)
			self:StopCandyBar(self.bars[i].id)
			self:ReallyStopBar(self.bars[i].id)
			break
		end
	end
	for i = 1, 20 do if not self.bars[i].id then slot = i; break end end

	if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r resolved slot="..tostring(slot).." id="..tostring(id)) end
	if not slot then
		if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r StartTimer bail: no free bar slot (all 20 in use)") end
		return
	end

	self.bars[slot].id     = id
	self.bars[slot].timer  = timer
	self.bars[slot].name   = name
	self.bars[slot].rank   = rank
	self.bars[slot].target = target
	self.bars[slot].group  = timer.x.gr
	self.bars[slot].guid   = explicitGuid -- set only via Nampower path; used for reliable death-based clearing
	self.bars[slot].npgroup = explicitGroup -- set only for boxed per-target Nampower bars

	local duration = explicitDuration or ((timer.x.d and self:GetDuration(timer.d, timer.x.d, rank, timer.cp) or timer.d) + durmod)
	self.bars[slot].expireTime = GetTime() + duration
	self.bars[slot].warned = false
	local text
	if explicitGroup and self.db.profile.showtargetheader ~= false then
		-- Boxed per-target Nampower bar with the header shown: the target
		-- is already named above the box, so the bar itself just shows the
		-- spell name.
		text = name
	else
		-- Either a non-boxed bar, or a boxed bar with the header turned off
		-- (showtargetheader = false) -- in both cases fall back to the
		-- classic per-bar text with $t/$s substitution, same as Chronometer
		-- displayed bars before per-target boxes existed.
		text = target == "none" and name or self.db.profile.text
		text = gsub(text, "$t", target)
		text = gsub(text, "$s", name)
	end
	local icon = timer.x.tx or explicitIcon or self:GetTexture(name, timer.x)
	local color = timer.x.cr or self.db.profile.barcolor
	color = convertcolor(color)
	local fade = 0.5

	if timer.x.rc and self.db.profile.ghost then
		fade = self.db.profile.ghost
	end

	local ok, err = pcall(function()
		local group = explicitGroup
		if not group then
			if target == "none" and self.db.profile.separateevents ~= false then
				group = "ChronometerEvents"
			else
				group = "Chronometer"
			end
		end
		self:RegisterCandyBar(id, duration, text, icon, color[1], color[2], color[3], 1,0 ,0)
		self:RegisterCandyBarWithGroup(id, group)
		if self.db.profile.barscale then self:SetCandyBarScale(id, self.db.profile.barscale) end
		if self.db.profile.barwidth then self:SetCandyBarWidth(id, self.db.profile.barwidth) end
		if self.db.profile.barheight then self:SetCandyBarHeight(id, self.db.profile.barheight) end
		if self.db.profile.iconposition then self:SetCandyBarIconPosition(id,self.db.profile.iconposition) end
		if self.db.profile.spacing then self:SetCandyBarGroupVerticalSpacing(group, self.db.profile.spacing) end
		if self.db.profile.textsize then self:SetCandyBarFontSize(id, self.db.profile.textsize) end
		if self.db.profile.bartex then self:SetCandyBarTexture(id, media:Fetch('statusbar', self.db.profile.bartex)) end
		if self.db.profile.textcolor then local c = convertcolor(self.db.profile.textcolor); self:SetCandyBarTextColor(id, c[1], c[2], c[3] ) end
		if self.db.profile.bgcolor then local c = convertcolor(self.db.profile.bgcolor); self:SetCandyBarBackgroundColor(id, c[1], c[2], c[3] , self.db.profile.bgalpha) end
		if self.db.profile.bordercolor then local c = convertcolor(self.db.profile.bordercolor); self:SetCandyBarBorderColor(id, c[1], c[2], c[3] ) end
		if self.db.profile.bordertex then self:SetCandyBarBorderTexture(id, media:Fetch('border', self.db.profile.bordertex)) end
		self:SetCandyBarFade(id, fade, true)
		self:SetCandyBarCompletion(id, self.StopBar, self, id)
		self:SetCandyBarReversed(id, self.db.profile.reverse)
		self:SetCandyBarOnClick(id, function (...) self:CandyOnClick(unpack(arg)) end, timer.x.rc, timer.x.mc)
		self:StartCandyBar(id, true)
	end)
	if not ok and Chronometer_NPDebug then
		self:NPLog("|cffff3333Chronometer NP ERROR|r bar creation failed: "..tostring(err))
	elseif Chronometer_NPDebug then
		self:NPLog("|cff33ccffChronometer NP|r bar creation completed OK, icon="..tostring(icon))
	end
end

-- Recolors any active bar whose remaining time has dropped under the
-- configured warning threshold, so an expiring dot catches your eye even
-- across several boxes at once. Runs on a repeating timer (see OnEnable);
-- bails immediately if the option is off. A bar only gets recolored once
-- (via the .warned flag) rather than every tick; a refreshed or newly
-- created bar always starts with warned=false (see StartTimer/RunTest), so
-- it naturally re-arms itself with no extra reset logic needed here.
function Chronometer:CheckExpireWarnings()
	if not self.db.profile.warnenabled then return end
	local threshold = self.db.profile.warnthreshold or 3
	local now = GetTime()
	local i
	for i = 1, 20 do
		local bar = self.bars[i]
		if bar.id and bar.expireTime and not bar.warned then
			local remaining = bar.expireTime - now
			if remaining <= threshold and remaining > 0 then
				bar.warned = true
				local ok, err = pcall(self.SetCandyBarColor, self, bar.id, 1, 0, 0)
				if not ok and Chronometer_NPDebug then
					self:NPLog("|cffff3333Chronometer|r expiring-soon warning color call failed: "..tostring(err))
				end
			end
		end
	end
end

function Chronometer:GetDuration(duration, record, rank, cp)
	if record.rt then duration = record.rt[rank] or duration end
	if record.rs then duration = duration + (rank-1) * record.rs end
	
	--local combopoints = GetComboPoints('player', 'target')
	--self:Print("CP" ..  cp)
	--self:Print("combopoints" ..  combopoints)

	if record.cp then duration = duration + (cp - 1) * record.cp end --or combopoints) - 1) * record.cp end
	
	
	
	if record.tn then
		if type(record.tn) == "string" then record.tn = self:GetTalentPosition(record.tn) end
		local _,_,_,_, tr = GetTalentInfo(unpack(record.tn))
		if tr > 0 then
			local gain = record.tt and record.tt[tr] or (record.tb + (tr-1) * (record.ts or record.tb))
			duration = duration + (record.tp and (duration/100) * gain or gain)
		end
	end
	return duration
end

function Chronometer:GetTexture(name, record)
	if record.xn then name = record.xn end
	record.tx = BS:GetSpellIcon(name)
	return record.tx
--[[	
	local i = 1
	while true do
		local nm = GetSpellName(i, BOOKTYPE_SPELL)
		if not nm then break
		elseif nm == name then
			record.tx = GetSpellTexture(i, BOOKTYPE_SPELL)
			return record.tx
		end
		i = i + 1
	end
	local tp = self:GetTalentPosition(name)
	if tp then
		local _, tx = GetTalentInfo(unpack(tp))
		record.tx = tx
		return record.tx
	end
	if HasPetSpells() then
		for i =1, NUM_PET_ACTION_SLOTS do
			local nm, _, tx = GetPetActionInfo(i)
			if nm == name then record.tx = tx; return record.tx end
		end
	end
]]
end

function Chronometer:GetTalentPosition(name)
	for i = 1, GetNumTalentTabs() do
		for j = 1, GetNumTalents(i) do
			if GetTalentInfo(i, j) == name then return {i, j} end
		end
	end
end

--<< ====================================================================== >>--
-- Bar Processing                                                             --
--<< ====================================================================== >>--

-- I hate having special-purpose stuff in here, but I guess banish is pretty unique as far as bar timers go
function Chronometer:IsBanished(target)
	for i = 1, 20 do
		if self.bars[i].id then
			if self.bars[i].target == target and self.bars[i].name == BS["Banish"] then
				return true
			end
		end
	end
	return false
end

function Chronometer:CleanGroup(group, target)
	local forall = self.groups[group].fa
	for i = 20, 1, -1 do
		if self.bars[i].group and self.bars[i].group == group then
			if forall then
				self:StopCandyBar(self.bars[i].id)
				self:StopBar(self.bars[i].id)
			elseif self.bars[i].target == target then
				self:StopCandyBar(self.bars[i].id)
				self:StopBar(self.bars[i].id)
				break
			end
		end
	end
end

function Chronometer:KillBar(name, unit, guid)
	for i = 20, 1, -1 do
		if self.bars[i].id then
			if self.bars[i].name == name then
				if guid then
					-- Guid-aware caller (the Nampower poll cleanup): match
					-- the exact tracked unit only, so two different mobs
					-- sharing a name can't clear each other's bars.
					if self.bars[i].guid == guid then
						self:StopCandyBar(self.bars[i].id)
						return self:StopBar(self.bars[i].id)
					end
				else
					if not unit then
						if self.bars[i].timer.k.t then unit = UnitName("player") else unit = "none" end
					end
					if self.bars[i].target == unit then
						self:StopCandyBar(self.bars[i].id)
						return self:StopBar(self.bars[i].id)
					end
				end
			end
		end
	end
end

function Chronometer:KillBars(unit)
	if unit and UnitExists("target") and UnitName("target") == unit and not UnitIsDeadOrGhost("target") then return end
	for i = 20, 1, -1 do
		if self.bars[i].id then
			-- Nampower-tracked bars (self.bars[i].guid set) already have
			-- their own guid-authoritative death detection (UNIT_DIED
			-- matched by guid, plus the poll-based miss debounce). Skip
			-- them here so a different mob that merely shares a name (e.g.
			-- another "Shardtooth Mauler" in the same pack) dying can't
			-- incorrectly wipe bars for the one you're still fighting.
			if not self.bars[i].guid and (not unit or self.bars[i].target == unit) then
				self:SetCandyBarFade(self.bars[i].id, 0.5, true)
				self:StopCandyBar(self.bars[i].id)
				self:ReallyStopBar(self.bars[i].id)
			end
		end
	end
end

function Chronometer:StopBar(id)
	if self.db.profile.ghost and self.db.profile.ghost > 0 then
		self:ScheduleEvent("ChronometerReallyStop"..id, self.ReallyStopBar, self.db.profile.ghost, self, id)
	else
		self:ReallyStopBar(id)
	end
end

function Chronometer:ReallyStopBar(id)
	self:CancelScheduledEvent("ChronometerReallyStop"..id)
	local clearedGuid
	for i = 1, 20 do
		if self.bars[i].id == id then
			clearedGuid = self.bars[i].guid
			for k in self.bars[i] do self.bars[i][k] = nil end
		end
	end
	for i = 1, 19 do
		if not self.bars[i].id then
			local temp = self.bars[i]
			for j = i + 1, 20 do
				if self.bars[j].id then
					self.bars[i] = self.bars[j]; self.bars[j] = temp; temp = nil
					break
				end
			end
			if temp then break end
		end
	end
	-- ReallyStopBar is the single point every bar-clearing path (legacy
	-- chat-log death handling, PLAYER_DEAD, the ghost-fade timeout, and the
	-- Nampower poll/UNIT_DIED paths) funnels through. Releasing the target's
	-- box slot here -- rather than only from the Nampower-specific call
	-- sites -- keeps npTargetSlotUsed/npTargetGroups from getting orphaned
	-- (a box left stuck on screen, its slot number unusable) when a bar gets
	-- cleared by one of those other paths instead.
	if clearedGuid and self.npTargetGroups and self.npTargetGroups[clearedGuid] then
		self:NPResizeOrReleaseTargetBox(clearedGuid)
	end
end

function Chronometer:CandyOnClick(id, button, reactive, middlecast)
	if button == "RightButton" then
		MouselookStart()
		Chronometer.rightclick = true
		self:ScheduleEvent(function() Chronometer.rightclick = false;  Chronometer:CancelScheduledEvent("ChronometerCheckMouselook") end, 0.5)
		self:ScheduleRepeatingEvent("ChronometerCheckMouselook",Chronometer.onClickStopCandyBar, 0.06, self, id)
	elseif button == "MiddleButton" and middlecast then
		for i = 1, 20 do
			if self.bars[i].id == id then
				return self:CastSpellOnUnit(middlecast, self.bars[i].target)
			end
		end
	elseif button == "LeftButton" and reactive then
		for i = 1, 20 do
			if self.bars[i].id == id then
				if self.bars[i].rank > 0 then
					return self:CastSpellOnUnit(self.spellcache:GetSpellNameText(self.bars[i].name, self.bars[i].rank), self.bars[i].target)
				else
					return self:CastSpellOnUnit(self.bars[i].name, self.bars[i].target)
				end
			end
		end
	end
end

function Chronometer:onClickStopCandyBar(id)
	if Chronometer.rightclick and not IsMouselooking() then
		self:SetCandyBarFade(id, 0.5, true)
		self:StopCandyBar(id)
		self:StopBar(id)
	end
end

-- This is blatantly stolen from Clique
function Chronometer:CastSpellOnUnit(spell, unit)

	local restore = nil
	local hadtarget = UnitExists("target")
	
	if unit and unit ~= "none" then
		if hadtarget and UnitName("target") ~= unit then
			restore = true
		end

		TargetByName(unit, true)
	end
	
	CastSpellByName(spell)

	if restore then
		TargetLastTarget()
	elseif not hadtarget then
		ClearTarget()
	end
end

--<< ====================================================================== >>--
-- Anchor Processing                                                          --
--<< ====================================================================== >>--

-- Toggles the vis of the anchors
function Chronometer:ToggleAnchor()
	if self.anchor:IsVisible() then
		self.anchor:Hide()
	else
		self.anchor:Show()
	end
end

function Chronometer:ToggleEventAnchor()
	if self.eventAnchor:IsVisible() then
		self.eventAnchor:Hide()
	else
		self.eventAnchor:Show()
	end
end

-- Creates the anchor frames
function Chronometer:CreateAnchor(text, cRed, cGreen, cBlue, positionKey)
	positionKey = positionKey or "barposition"
	local f = CreateFrame("Button", nil, UIParent)
	f:SetWidth(200)
	f:SetHeight(25)

	f.owner = self
	f.positionKey = positionKey

	local savedPos = self.db.profile[positionKey]
	if savedPos and savedPos.x and savedPos.y then
		f:ClearAllPoints()
		f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", savedPos.x, savedPos.y)
	else
		f:SetPoint("CENTER", UIParent, "CENTER", 0, 50)
	end

	f:SetScript("OnDragStart", function() this:StartMoving() end )
	f:SetScript("OnDragStop",
		function()
			this:StopMovingOrSizing()
			local _, _, _, x, y = this:GetPoint()
			this.owner.db.profile[this.positionKey].x = math.floor(x)
			this.owner.db.profile[this.positionKey].y = math.floor(y)
        end)

	f:SetBackdrop({bgFile = "Interface/Tooltips/UI-Tooltip-Background",
                                            edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
                                            tile = false, tileSize = 16, edgeSize = 16,
                                            insets = { left = 5, right =5, top = 5, bottom = 5 }})
	f:SetBackdropColor(cRed,cGreen,cBlue,.6)
	f:SetMovable(true)
	f:RegisterForDrag("LeftButton")

	f.Text = f:CreateFontString(nil, "OVERLAY")
	f.Text:SetFontObject(GameFontNormalSmall)
	f.Text:ClearAllPoints()
	f.Text:SetTextColor(1, 1, 1, 1)
	f.Text:SetWidth(200)
	f.Text:SetHeight(25)
	f.Text:SetPoint("TOPLEFT", f, "TOPLEFT")
	f.Text:SetJustifyH("CENTER")
	f.Text:SetJustifyV("MIDDLE")
	f.Text:SetText(text)

	-- Match pfUI's flat/shadowed frame look when pfUI is loaded and the
	-- Match pfUI Style option is on, same approach as other addons' options
	-- windows (see e.g. CombatLedger's UI_Options.lua): reskin via pfUI's
	-- API, then reassert our own accent color afterward since CreateBackdrop
	-- resets it to pfUI's default.
	if pfUI and pfUI.api and self.db.profile.matchpfui ~= false then
		pcall(function()
			pfUI.api.CreateBackdrop(f)
			pfUI.api.CreateBackdropShadow(f)
		end)
		f:SetBackdropBorderColor(cRed, cGreen, cBlue, 1)
	end

	f:Hide()

	return f
end

--<< ====================================================================== >>--
-- Event/Hook processing                                                         --
--<< ====================================================================== >>--

-- On-Kill processing
function Chronometer:COMBAT_DEATH(event, info)
	if not self.db.profile.fadeonkill then return end
	if info.type == "experience" then
		-- If it's banished, then it can't possibly die - must be a duplicate NPC name
		if info.source and not self:IsBanished(info.source) then
			self:ScheduleEvent(self.KillBars, 0.5, self, info.source)
			return
		end
	elseif info.victim ~= ParserLib_SELF then
		self:ScheduleEvent(self.KillBars, 0.5, self, info.victim)
		return
	end
end

-- On-Fade processing
function Chronometer:SPELL_FADE(event, info)
	if not self.db.profile.fadeonfade then return end
	-- I hate special casing stuff like this - but let's not ever let a banish bar fade
	if info.skill == BS["Banish"] then return end
	if info.type == "fade" then
		if info.victim == ParserLib_SELF then
			return self:KillBar(info.skill)
		else
			return self:KillBar(info.skill, info.victim)
		end
	end
end

-- Buff/Debuff handling
function Chronometer:SPELL_PERIODIC(event, info)
	local _, aura, rank, unit, isgain

	if info.type == "buff" then
		isgain = 1
	elseif info.type == "debuff" then
		isgain = nil
	elseif info.isDOT then
	else
		return
	end

	if info.victim ~= ParserLib_SELF then
		unit = info.victim
	end
	aura = info.skill
	_, _, rank = string.find(aura,"%s([IVX]+)[^u]")
	if rank then
		rank = latins[rank]
		aura = string.gsub(aura,"%s([IVX]+)[^u]","")
	end
	
	self:Debug(join({aura,rank}," | "))
	
	if aura == "Deep Wound" then aura = "Deep Wounds"  end   
	
	local timer = self.timers[self.EVENT][aura]	
	if timer and timer.k.g == isgain and not info.isDOT and (timer.x.a or (timer.v and timer.v > GetTime())) then
		if timer.k.t then
			if not unit then unit = UnitName("player") end
			if timer.k.s then
				if timer.t and timer.t ~= unit then return end
			else
				if not UnitExists("target") or unit ~= UnitName("target") then return end
			end
		else
			if not timer.k.s or not unit then unit = "none" else return end
		end
		timer.v = nil; timer.t = nil;
		self:StartTimer(timer, aura, unit, rank)
	elseif timer and  info.isDOT and not timer.x.a then
		timer.v = nil; timer.t = nil;
		self:StartTimer(timer, aura, "none")
	end
end


function Chronometer:SELF_CRITS(event, info)
		-- Process refresh-on-crit buffs (flurry)
	if info.type == "hit" and info.source == ParserLib_SELF and info.isCrit then
		for i = 1, 20 do
			if self.bars[i].id then
				if self.bars[i].timer.x.romc then
					self:StartTimer(self.bars[i].timer, self.bars[i].name, self.bars[i].target, self.bars[i].rank)
				end
			end
		end
	end
end

-- Now spellcast handling - the big one

--<< ====================================================================== >>--
-- Helpers                                                                    --
--<< ====================================================================== >>--

function Chronometer:PLAYER_DEAD()
	self.active = {}
	self.captive = {}

	local unit = UnitName("player")
	for i = 20, 1, -1 do
		if self.bars[i].id then
			if self.bars[i].target == unit or (self.bars[i].target == "none" and self.bars[i].timer.k.g) then
				self:SetCandyBarFade(self.bars[i].id, 0.5, true)
				self:StopCandyBar(self.bars[i].id)
				self:ReallyStopBar(self.bars[i].id)
			end
		end
	end
end

--<< ====================================================================== >>--
-- Catch Spellcast                                                            --
--<< ====================================================================== >>--
function Chronometer:UseAction(slot, clicked, onself)
	if not GetActionText(slot) and HasAction(slot) then
		self.gratuity:SetAction(slot)
		spellName = self.gratuity:GetLine(1)
		spellRank = self.gratuity:GetLine(1, true)
		local name, _, _, _, rank = self.spellcache:GetSpellData(spellName, spellRank)
		local timer = self.timers[Chronometer.SPELL][name]
		if timer then
			self:CatchSpellcast(timer, name, rank, onself)
		end
	end
	return self.hooks["UseAction"](slot, clicked, onself)
end

function Chronometer:CastSpell(index, booktype)
	local name, rank = GetSpellName(index, booktype)
	local timer = self.timers[Chronometer.SPELL][name]
	if timer then
		if not rank or rank == "" then
			rank = 0
		else
			rank = self.spellcache:GetRankNumber(rank)
		end
		self:CatchSpellcast(timer, name, rank)
	end
	return self.hooks["CastSpell"](index, booktype)
end

function Chronometer:CastSpellByName(text, onself)
	local name, _, _, _, rank = self.spellcache:GetSpellData(text, nil)
	local timer = self.timers[Chronometer.SPELL][name]
	if timer then
		self:CatchSpellcast(timer, name, rank, oneself)
	end
	return self.hooks["CastSpellByName"](text, onself)
end

function Chronometer:CatchSpellcast(timer, name, rank, onself)
	-- Record that the player just attempted to cast this spell, regardless
	-- of whether the Nampower path below suppresses further handling. The
	-- Nampower poll loop uses this as corroborating evidence to tell a
	-- genuine mid-fight refresh apart from an aura-snapshot glitch that
	-- reports a bogus duration reset with no real cast behind it.
	if self.npEnabled then
		self.npLastCastAttempt = self.npLastCastAttempt or {}
		self.npLastCastAttempt[name] = GetTime()
	end

	-- If Nampower is tracking this spell's aura application/duration directly
	-- (see InitNampowerTracking), skip the old client-side guess entirely so we
	-- don't create a second, less accurate bar alongside the Nampower-driven one.
	-- Checked directly against self.timers[self.SPELL] (not a cached snapshot)
	-- so this stays correct even if timers get registered after OnEnable runs.
	if self.npEnabled and self.timers[self.SPELL][name] then
		if Chronometer_NPDebug then self:NPLog("|cff33ccffChronometer NP|r CatchSpellcast: suppressing legacy path for "..tostring(name)) end
		return
	end
	local unit
	if timer.k.t then
		if timer.k.s then
			if onself and onself == 1 then unit = UnitName("player")
			elseif UnitExists("target") then
				if timer.k.g then
					if UnitIsFriend("player", "target") then unit = UnitName("target") end
				else
					if UnitCanAttack("player", "target") then unit = UnitName("target") end
				end
			end
		else
			if UnitExists("target") then unit = UnitName("target") else return end
		end
	else
		unit = "none"
	end	
	local cp = GetComboPoints()
	if cp>0 then timer.cp = cp end
	table.insert(self.captive, {t=timer, n=name, u=unit, r=rank})
end

--<< ====================================================================== >>--
-- Catch Spellcast Target                                                     --
--<< ====================================================================== >>--
function Chronometer:SpellTargetUnit(unit)
	for k, captive in pairs(self.captive) do
		if not captive.u then
			captive.u = UnitName(unit)
		end
	end
	return self.hooks["SpellTargetUnit"](unit)
end

function Chronometer:TargetUnit(unit)
	for k, captive in pairs(self.captive) do
		if not captive.u then
			captive.u = UnitName(unit)
		end
	end
	return self.hooks["TargetUnit"](unit)
end

function Chronometer:OnMouseDown()
	for k, captive in pairs(self.captive) do
		if not captive.u and arg1 == "LeftButton" and UnitExists("mouseover") then
			captive.u = UnitName("mouseover")
		end
	end
	return self.hooks[WorldFrame]["OnMouseDown"](WorldFrame, arg1)
end

--<< ====================================================================== >>--
-- Complete Spellcast                                                         --
--<< ====================================================================== >>--
function Chronometer:SPELLCAST_START()
	
end

function Chronometer:SPELLCAST_STOP()
	--self:Print("--CP" .. GetComboPoints())
	local captive = self.captive[1]
	if captive then

		-- We don't know for sure that the spell hit yet, but go ahead and activate events or else we might miss them
		if captive.t and captive.t.x.ea then
			for name, valid in pairs(captive.t.x.ea) do
				local event = self.timers[Chronometer.EVENT][name]
				event.r = self.captive.r
				event.v = GetTime() + valid
				if captive.u ~= "none" then event.t = captive.u end
			end
		end

		if captive.u == "none" then
	--		self:Print("-_-CP" .. captive.cp)
			self:StartTimer(captive.t,captive.n, captive.u, captive.r)
		else
			self.active[captive.n] = {t=captive.t, n=captive.n, u=captive.u, r=captive.r}
			--self.active[captive.n].t.cp = captive.t.cp
			self:ScheduleEvent(self.CompleteCast, 0.5, self, captive.n)
		end
	end
	self.captive = {}
end

function Chronometer:CompleteCast(name)
	local active = self.active[name]
	if active and active.t then
		self:StartTimer(active.t, active.n, active.u, active.r, -0.5)
		self.active[name] = nil
	end
end

--<< ====================================================================== >>--
-- Drop Spellcast                                                             --
--<< ====================================================================== >>--
function Chronometer:SpellStopCasting()
	self.captive = {}
	return self.hooks["SpellStopCasting"]()
end

function Chronometer:SpellStopTargeting()
	self.captive = {}
	return self.hooks["SpellStopTargeting"]()
end

function Chronometer:SPELL_FAILED(event, info)
	for k, captive in pairs(self.captive) do
		if captive.n == info.skill then
			table.remove(self.captive, k)
			break
		end
	end
end

function Chronometer:SPELLCAST_INTERRUPTED()
	for k, active in pairs(self.active) do
		-- The spell missed - disable events activated by this spell
		if active.t and active.t.x.ea then
			for name, valid in pairs(active.t.x.ea) do
				local event = self.timers[Chronometer.EVENT][name]
				event.r = nil; event.v = nil; event.t = nil
			end
		end
	end

	self.active = {}
end

function Chronometer:SELF_DAMAGE(event, info)
	local active = self.active[info.skill]
	if active and info.type == "miss" and info.victim == active.u then

		-- The spell missed - disable events activated by this spell
		if active.t and active.t.x.ea then
			for name, valid in pairs(active.t.x.ea) do
				local event = self.timers[Chronometer.EVENT][name]
				event.r = nil; event.v = nil; event.t = nil
			end
		end
		self.active[info.skill] = nil
	elseif active and info.type == "hit" and info.victim == active.u then
		if active.t and active.t.x.ea then
			for name, valid in pairs(active.t.x.ea) do
				local event = self.timers[Chronometer.EVENT][name]
				for i = 1, 20 do
					if self.bars[i].id and self.bars[i].id == name.."-"..info.victim then
						self:StartTimer(self.bars[i].timer, self.bars[i].name, self.bars[i].target, self.bars[i].rank)
					end
				end
			end
		end
	end
end

function Chronometer:SELF_HITS(event, info)
	-- Process refresh-on-hit debuffs (judgements)
	if info.type == "hit" and info.source == ParserLib_SELF then
		for i = 1, 20 do
			if self.bars[i].id then
				if self.bars[i].target == info.victim and self.bars[i].timer.x.rom then
					self:StartTimer(self.bars[i].timer, self.bars[i].name, self.bars[i].target, self.bars[i].rank)
				end
			end
		end
	end
end

--<< ====================================================================== >>--
-- Nampower-driven tracking (server-authoritative DoT/HoT timers)             --
--<< ====================================================================== >>--
-- Replaces client-side cast-hook guessing with a live poll of Nampower's
-- C_UnitAuras compatibility API (the same API the nameplate addon on this
-- server uses for its debuff icons). Rather than reacting to cast-time
-- events -- which fire once per aura EFFECT rather than once per cast, can
-- omit the target GUID, and require guessing whether an aura got overwritten
-- -- this just asks "what auras, cast by me, are currently on this unit?"
-- every poll and mirrors that truth directly. Multi-effect spells, curses
-- that coexist, refreshes, and early removal (dispel/overwrite) are all
-- handled for free, since we're reading the same live state the nameplates
-- read rather than reconstructing it from a stream of cast-time events.
--
-- Only affects spells that exist in self.timers[Chronometer.SPELL] -- i.e.
-- the DoT/HoT timers this addon already knows about. Everything else
-- (cooldown/event timers, procs, etc.) keeps using the existing chat-log/
-- hook based system untouched. Scope: debuffs you cast on your current
-- target, and buffs you cast on yourself (matches the addon's existing
-- "targeted" (k.t) timer semantics).

-- Logs a debug message to chat AND appends a plain-text (no color codes)
-- copy into self.npDebugLog, so /npdebugdump can show the whole trace in a
-- selectable text box for easy copy/paste.
function Chronometer:NPLog(msg)
	DEFAULT_CHAT_FRAME:AddMessage(msg)
	if not self.npDebugLog then self.npDebugLog = {} end
	local plain = gsub(msg, "|c%x%x%x%x%x%x%x%x", "")
	plain = gsub(plain, "|r", "")
	table.insert(self.npDebugLog, plain)
	if table.getn(self.npDebugLog) > 500 then table.remove(self.npDebugLog, 1) end
end

-- Popup with a selectable multi-line EditBox containing the full debug log,
-- text pre-highlighted so Ctrl+C copies everything immediately.
function Chronometer:ShowNPDebugLog()
	if not self.npDebugLog or table.getn(self.npDebugLog) == 0 then
		DEFAULT_CHAT_FRAME:AddMessage("Chronometer NP debug log is empty. Turn on /npdebug and reproduce the issue first.")
		return
	end

	if not ChronometerNPDebugFrame then
		local f = CreateFrame("Frame", "ChronometerNPDebugFrame", UIParent)
		f:SetWidth(560)
		f:SetHeight(420)
		f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		f:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 32, edgeSize = 32,
			insets = { left = 11, right = 12, top = 12, bottom = 11 }
		})
		f:SetFrameStrata("DIALOG")
		f:SetMovable(true)
		f:EnableMouse(true)
		f:RegisterForDrag("LeftButton")
		f:SetScript("OnDragStart", function() this:StartMoving() end)
		f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)

		local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		title:SetPoint("TOP", f, "TOP", 0, -14)
		title:SetText("Chronometer Nampower Debug Log (Ctrl+A, Ctrl+C to copy)")

		local close = CreateFrame("Button", "ChronometerNPDebugFrameClose", f, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)

		local scroll = CreateFrame("ScrollFrame", "ChronometerNPDebugScroll", f, "UIPanelScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -36)
		scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -32, 14)

		local edit = CreateFrame("EditBox", "ChronometerNPDebugEditBox", scroll)
		edit:SetMultiLine(true)
		edit:SetFontObject(ChatFontNormal)
		edit:SetWidth(490)
		edit:SetAutoFocus(false)
		edit:SetScript("OnEscapePressed", function() ChronometerNPDebugFrame:Hide() end)
		scroll:SetScrollChild(edit)

		f.editBox = edit

		-- Match pfUI's flat/shadowed frame look when pfUI is loaded and the
		-- Match pfUI Style option is on, same approach as other addons'
		-- options windows (see e.g. CombatLedger's UI_Options.lua).
		if pfUI and pfUI.api and self.db.profile.matchpfui ~= false then
			pcall(function()
				pfUI.api.CreateBackdrop(f)
				pfUI.api.CreateBackdropShadow(f)
				pfUI.api.SkinCloseButton(close)
			end)
		end
	end

	ChronometerNPDebugFrame.editBox:SetText(table.concat(self.npDebugLog, "\n"))
	ChronometerNPDebugFrame.editBox:HighlightText()
	ChronometerNPDebugFrame.editBox:SetFocus()
	ChronometerNPDebugFrame:Show()
end

function Chronometer:InitNampowerTracking()
	local hasAuraAPI = type(C_UnitAuras) == "table" and type(C_UnitAuras.GetUnitAuras) == "function"

	if not hasAuraAPI then
		self:Debug("Chronometer: C_UnitAuras not found (Nampower not loaded or lacks the ClassicAPI aura shim), using legacy spell tracking.")
		self.npEnabled = false
		return
	end

	self.npEnabled = true
	self.npAuraTracked = {} -- key = "<spellName>-<guid>" -> {expirationTime, name, target, guid}
	self.npTargetGroups = {}     -- guid -> {slot, groupName, box, header}
	self.npTargetSlotUsed = {}   -- slot number -> guid
	self.npTargetSlotFrames = {} -- slot number -> {box, header, groupName} (reused across guids)
	self.npLastCastAttempt = {}  -- spellName -> GetTime() of last cast attempt (see CatchSpellcast)

	self:NPLog("|cff33ccffChronometer NP|r UnitIsVisible available: "..tostring(type(UnitIsVisible) == "function"))

	self:RegisterEvent("UNIT_AURA")
	self:RegisterEvent("PLAYER_TARGET_CHANGED")
	self:RegisterEvent("UNIT_DIED") -- still useful as an immediate safety-net clear

	-- Safety-net poll in case an UNIT_AURA event is ever missed (addon load
	-- order, event storms, etc.) -- the event handlers below make this mostly
	-- redundant in normal play, but keep tracking eventually self-correcting.
	self:ScheduleRepeatingEvent("ChronometerNPPoll", self.NPPollAll, 1, self)
end

-- Gets (creating if needed) the boxed per-target group for a multi-dotted
-- enemy. Each distinct target gets its own header ("Target #N: MobName"),
-- positioned in its own row, so DoTs on different mobs never mix in the same
-- visual list. Slot numbers are stable positions (reused by whichever target
-- currently occupies them), not tied to a specific mob.
function Chronometer:NPGetOrCreateTargetGroup(guid, displayName)
	if self.npTargetGroups[guid] then return self.npTargetGroups[guid] end

	local slot = 1
	while self.npTargetSlotUsed[slot] do slot = slot + 1 end
	self.npTargetSlotUsed[slot] = guid

	local frames = self.npTargetSlotFrames[slot]
	if not frames then
		local barHeightForIcon = self.db.profile.barheight or 16
		-- Extra room beyond the bar's own width: the icon sits outside the
		-- bar (roughly one bar-height wide) and isn't counted in barwidth.
		local boxWidth = (self.db.profile.barwidth or 200) + barHeightForIcon + 20

		-- Just an invisible anchor frame now (no border/background) -- only
		-- holds the header and gives subsequent slots a stable point to
		-- stack under.
		local box = CreateFrame("Frame", "ChronometerTargetBox"..slot, UIParent)
		box:SetWidth(boxWidth)
		box:SetHeight(18)

		if slot == 1 then
			box:SetPoint("TOPLEFT", self.anchor, "BOTTOMLEFT", 0, -22)
		else
			local prev = self.npTargetSlotFrames[slot - 1]
			if self.db.profile.targetvertical then
				box:SetPoint("TOPLEFT", prev.box, "BOTTOMLEFT", 0, -(self.db.profile.targetspacing or 80))
			else
				box:SetPoint("TOPLEFT", prev.box, "TOPRIGHT", self.db.profile.targetspacing or 80, 0)
			end
		end

		local headerButton = CreateFrame("Button", "ChronometerTargetHeader"..slot, box)
		headerButton:SetPoint("TOP", box, "TOP", 0, 0)
		headerButton:SetWidth(boxWidth)
		headerButton:SetHeight(14)
		headerButton:RegisterForClicks("LeftButtonUp")
		headerButton:SetScript("OnClick", function()
			local f = self.npTargetSlotFrames[slot]
			-- Nampower extends every unit-token string parameter (including
			-- TargetUnit's) to also accept a raw GUID hex string, so we can
			-- target the exact unit directly -- no name-matching ambiguity
			-- even if two different mobs share a name. These boxes only
			-- ever exist while Nampower's aura API is active (see
			-- InitNampowerTracking), so TargetUnit(guid) is always safe here.
			if f and f.guid and self.db.profile.showtargetheader ~= false and self.db.profile.targetheaderclickable then
				TargetUnit(f.guid)
			end
		end)

		local header = headerButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		header:SetPoint("TOP", headerButton, "TOP", 0, 0)
		header:SetWidth(boxWidth)
		header:SetJustifyH("CENTER")

		local groupName = "ChronometerTarget"..slot
		self:RegisterCandyBarGroup(groupName)
		self:SetCandyBarGroupPoint(groupName, "TOP", box, "TOP", 0, -16)
		self:SetCandyBarGroupGrowth(groupName, self.db.profile.growup)
		if self.db.profile.spacing then self:SetCandyBarGroupVerticalSpacing(groupName, self.db.profile.spacing) end

		frames = { box = box, header = header, headerButton = headerButton, groupName = groupName }
		self.npTargetSlotFrames[slot] = frames
	else
		frames.box:Show()
	end

	frames.displayName = displayName
	frames.guid = guid
	self:NPUpdateTargetHeader(frames, slot)
	self:NPUpdateTargetBoxBackground(frames)

	self.npTargetGroups[guid] = { slot = slot, groupName = frames.groupName, box = frames.box, header = frames.header }
	return self.npTargetGroups[guid]
end

-- Sets a target box's header text according to the showtargetheader option:
-- the slot number plus the target's name when on, or just the slot number
-- when off (in which case the target's name appears in the bar text
-- instead -- see the explicitGroup branch in StartTimer).
-- Shortens a target name to its first word plus the first letter of the
-- second word followed by a dot (e.g. "Reanimated Corpse" -> "Reanimated
-- C."). Names with only one word, or no name at all, are returned as-is.
function Chronometer:NPShortenName(name)
	if not name then return name end
	local firstWord, secondLetter = string.match(name, "^(%S+)%s+(%S)")
	if firstWord and secondLetter then
		return firstWord.." "..secondLetter.."."
	end
	return name
end

function Chronometer:NPUpdateTargetHeader(frames, slot)
	local showName = self.db.profile.showtargetheader ~= false
	if showName then
		local displayName = frames.displayName
		if self.db.profile.shortentargetname then
			displayName = self:NPShortenName(displayName)
		end
		frames.header:SetText("#"..slot..": "..(displayName or "?"))
	else
		frames.header:SetText("#"..slot)
	end

	-- Only show a hover highlight (and thus imply it's clickable) when the
	-- name is actually shown AND clicking is enabled -- otherwise clicking
	-- does nothing (see the OnClick guard in NPGetOrCreateTargetGroup), so a
	-- highlight would be misleading.
	if frames.headerButton then
		if showName and self.db.profile.targetheaderclickable then
			frames.headerButton:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
		else
			frames.headerButton:SetHighlightTexture(nil)
		end
	end
end

-- Shows or hides a background behind a target box's header (the "#N: Name"
-- text) according to the targetboxbg setting. Applied to the header button
-- specifically -- rather than the whole box, which grows with the bar count
-- -- so it stays scoped to just the target name and doesn't stretch down
-- over the bars.
function Chronometer:NPUpdateTargetBoxBackground(frames)
	if not frames.headerButton then return end
	if self.db.profile.targetboxbg then
		-- Prefer pfUI's own flat backdrop style when pfUI is loaded and
		-- Match pfUI Style is on, for visual consistency with the rest of
		-- the UI (see the anchor frame and the Nampower debug window above)
		-- -- otherwise fall back to the plain Tooltip texture. This
		-- function runs on every ~1 second poll tick, so the (potentially
		-- expensive, texture-creating) backdrop setup itself only happens
		-- once per frame -- cached via the pfuiBackdropApplied/
		-- plainBackdropApplied flags -- except when the applied style no
		-- longer matches what's currently wanted (e.g. Match pfUI Style
		-- just got toggled), in which case it's cleared and rebuilt so the
		-- change applies live rather than needing a reload.
		local wantPfui = (pfUI and pfUI.api and self.db.profile.matchpfui ~= false) and true or false
		if (wantPfui and frames.plainBackdropApplied) or (not wantPfui and frames.pfuiBackdropApplied) then
			frames.headerButton:SetBackdrop(nil)
			frames.pfuiBackdropApplied = nil
			frames.plainBackdropApplied = nil
		end
		if wantPfui and not frames.pfuiBackdropApplied then
			local ok = pcall(function()
				pfUI.api.CreateBackdrop(frames.headerButton)
			end)
			frames.pfuiBackdropApplied = ok
		end
		if not frames.pfuiBackdropApplied and not frames.plainBackdropApplied then
			frames.headerButton:SetBackdrop({
				bgFile = "Interface/Tooltips/UI-Tooltip-Background",
				tile = true, tileSize = 16,
				insets = { left = 3, right = 3, top = 2, bottom = 2 },
			})
			frames.plainBackdropApplied = true
		end
		frames.headerButton:SetBackdropColor(0, 0, 0, 0.5)
	else
		if frames.pfuiBackdropApplied or frames.plainBackdropApplied then
			frames.headerButton:SetBackdrop(nil)
			frames.pfuiBackdropApplied = nil
			frames.plainBackdropApplied = nil
		end
	end
end

-- Re-anchors all already-created per-target box frames using the current
-- targetspacing and targetvertical settings, so changing either option in
-- the config menu takes effect within the next poll tick instead of only on
-- the next newly-created box.
function Chronometer:NPRepositionTargetBoxes()
	if not self.npTargetSlotFrames then return end
	for slot, frames in pairs(self.npTargetSlotFrames) do
		self:NPUpdateTargetHeader(frames, slot)
		self:NPUpdateTargetBoxBackground(frames)
		frames.box:ClearAllPoints()
		if slot == 1 then
			frames.box:SetPoint("TOPLEFT", self.anchor, "BOTTOMLEFT", 0, -22)
		else
			local prev = self.npTargetSlotFrames[slot - 1]
			if prev then
				if self.db.profile.targetvertical then
					frames.box:SetPoint("TOPLEFT", prev.box, "BOTTOMLEFT", 0, -(self.db.profile.targetspacing or 80))
				else
					frames.box:SetPoint("TOPLEFT", prev.box, "TOPRIGHT", self.db.profile.targetspacing or 80, 0)
				end
			end
		end
	end
end

-- Resizes a target's box to fit its current bar count, or releases the slot
-- (hides the box, frees the slot number for reuse) once no bars remain.
function Chronometer:NPResizeOrReleaseTargetBox(guid)
	local g = self.npTargetGroups[guid]
	if not g then return end

	local count = 0
	for i = 1, 20 do
		if self.bars[i].id and self.bars[i].guid == guid and self.bars[i].npgroup == g.groupName then
			count = count + 1
		end
	end

	if count == 0 then
		g.box:Hide()
		self.npTargetSlotUsed[g.slot] = nil
		self.npTargetGroups[guid] = nil
	else
		local barHeight = self.db.profile.barheight or 16
		local spacing = self.db.profile.spacing or 0
		-- Header clearance (16px, matches the group's anchor offset) plus
		-- the bar stack itself -- this reserves enough vertical space that
		-- the next target's header/box won't overlap this one's bars.
		g.box:SetHeight(16 + count * (barHeight + spacing))
	end
end

-- Reconciles one unit's live, player-cast auras against Chronometer's DoT/HoT
-- timer table, and starts/refreshes/kills bars to match reality exactly.
function Chronometer:NPPollUnit(unit)
	if not UnitExists(unit) then return end
	local guid = UnitGUID(unit)
	if not guid then return end

	-- If the unit isn't currently visible (out of network/render range --
	-- e.g. kiting far enough away that the client loses fresh state for it),
	-- the aura data the client has for it can be stale or empty rather than
	-- genuinely reflecting "no auras". Skip this poll entirely rather than
	-- risk treating "we temporarily can't see it" as "its auras fell off",
	-- which would incorrectly kill a bar for a target that's still alive
	-- and still dotted. (Guarded with pcall/existence check since this API
	-- isn't guaranteed on every client/compat layer -- if it's unavailable,
	-- fall through to the normal poll and rely on the miss-counter below.)
	if type(UnitIsVisible) == "function" then
		local visOk, visible = pcall(UnitIsVisible, unit)
		if visOk and not visible then
			if Chronometer_NPDebug then
				self:NPLog("|cffff8800Chronometer NP poll|r skipping poll, unit not visible: "..tostring(unit))
			end
			return
		end
	end

	local isSelf = (unit == "player")
	local filter = isSelf and "HELPFUL|PLAYER" or "HARMFUL|PLAYER"
	local ok, auras = pcall(C_UnitAuras.GetUnitAuras, unit, filter)
	if not ok or not auras then return end

	local displayName = UnitName(unit)
	local seenThisPoll = {}
	local now = GetTime()

	for _, aura in ipairs(auras) do
		local timer = self.timers[self.SPELL][aura.name]
		if timer then
			local target = timer.k.t and displayName or "none"
			local key = aura.name.."-"..guid
			seenThisPoll[key] = true

			local timeleft
			if aura.expirationTime and aura.expirationTime > 0 then
				timeleft = aura.expirationTime - now
			else
				timeleft = aura.duration -- permanent-until-removed style aura; fall back to base duration
			end

			local existing = self.npAuraTracked[key]
			-- Nampower's aura snapshot isn't perfectly stable poll-to-poll:
			-- expirationTime can momentarily jitter for an UNRELATED aura
			-- right when the aura list's composition changes (e.g. a new
			-- dot getting added), even though nothing about that aura was
			-- actually recast. Testing showed this can be a multi-second
			-- jump, on multiple auras simultaneously, self-correcting the
			-- very next poll -- so tolerance alone isn't enough to filter
			-- it. Instead, require the SAME new expirationTime to show up on
			-- two consecutive polls before trusting it enough to tear down
			-- and rebuild the bar. A genuine refresh's new value persists on
			-- every subsequent poll, so it gets confirmed one poll later;
			-- a glitch reverts back to the old value and never confirms.
			local confirmedExpiration = existing and existing.expirationTime
			local pendingExpiration
			local isNewOrRefreshed
			local reason

			if not existing or not confirmedExpiration or not aura.expirationTime then
				isNewOrRefreshed = true
				confirmedExpiration = aura.expirationTime
				reason = "initial"
			elseif math.abs(confirmedExpiration - aura.expirationTime) > 1.0 then
				local castTime = self.npLastCastAttempt and self.npLastCastAttempt[aura.name]
				local recentCast = castTime and (now - castTime) <= 4
				if recentCast then
					-- Direct evidence the player actually cast this spell
					-- recently: trust the jump immediately, no need to wait
					-- for a second poll to agree.
					isNewOrRefreshed = true
					confirmedExpiration = aura.expirationTime
					reason = "cast-confirmed"
				elseif existing.pendingExpiration and math.abs(existing.pendingExpiration - aura.expirationTime) < 1.0 then
					-- No cast evidence, but the same new value has now shown
					-- up twice in a row -- fallback confirmation for cases
					-- our cast hooks can't see (e.g. a pet- or proc-applied
					-- dot). Testing showed a shim glitch's bogus value can
					-- also persist across polls, so this is weaker evidence
					-- than a real cast and is only used as a last resort.
					isNewOrRefreshed = true
					confirmedExpiration = aura.expirationTime
					reason = "poll-confirmed"
				else
					-- No cast evidence and only seen once -- most likely one
					-- of Nampower's known snapshot glitches (a bogus
					-- duration reset with no real recast behind it) rather
					-- than a genuine refresh. Leave the bar and our tracked
					-- baseline alone; remember this value in case it's a
					-- real refresh our hooks missed and it repeats.
					isNewOrRefreshed = false
					pendingExpiration = aura.expirationTime
					reason = "unconfirmed-jump"
				end
			else
				isNewOrRefreshed = false
			end

			if Chronometer_NPDebug then
				local status = isNewOrRefreshed and ("true["..tostring(reason).."]") or (pendingExpiration and "false(pending)" or "false")
				self:NPLog(string.format(
					"|cff33ccffChronometer NP poll|r unit=%s name=%s timeleft=%.1f new/refreshed=%s",
					unit, tostring(aura.name), timeleft or -1, status))
			end

			-- Enemy debuffs (not self-buffs) get boxed into their own
			-- per-target group so multi-dotting different mobs stays legible.
			local group
			if not isSelf and target ~= "none" then
				group = self:NPGetOrCreateTargetGroup(guid, displayName).groupName
			end

			if isNewOrRefreshed and timeleft and timeleft > 0 then
				self:StartTimer(timer, aura.name, target, 0, 0, timeleft, guid, aura.icon, group)
				if group then self:NPResizeOrReleaseTargetBox(guid) end
			end
			self.npAuraTracked[key] = { expirationTime = confirmedExpiration, pendingExpiration = pendingExpiration, name = aura.name, target = target, guid = guid }
		end
	end

	-- Anything we were tracking for this guid that didn't show up in this
	-- poll MIGHT be gone (expired, dispelled, or overwritten) -- but a
	-- single missed poll can also just be a transient visibility/range
	-- hiccup (see the UnitIsVisible guard above), so we require two misses
	-- in a row before actually clearing the bar. Being seen again resets
	-- this automatically, since a seen aura gets a fresh table below with
	-- no missCount on it.
	-- (A naturally-expired bar will usually have already self-completed via
	-- its own CandyBar countdown; StopBar/StopCandyBar here are harmless
	-- no-ops in that case.)
	for key, info in pairs(self.npAuraTracked) do
		if info.guid == guid and not seenThisPoll[key] then
			info.missCount = (info.missCount or 0) + 1
			local grace = self.db.profile.dotmissgrace or 5
			if info.missCount >= grace then
				if Chronometer_NPDebug then
					self:NPLog("|cffffaa33Chronometer NP poll|r no longer present after "..info.missCount.." consecutive misses, clearing: "..tostring(info.name).." / "..tostring(info.target))
				end
				self:KillBar(info.name, info.target, info.guid)
				self.npAuraTracked[key] = nil
			elseif Chronometer_NPDebug then
				self:NPLog("|cffffaa33Chronometer NP poll|r missed "..info.missCount.."/"..grace..", waiting for confirmation: "..tostring(info.name).." / "..tostring(info.target))
			end
		end
	end
	if not isSelf then self:NPResizeOrReleaseTargetBox(guid) end
end

function Chronometer:NPPollAll()
	self:NPPollUnit("player")
	self:NPPollUnit("target")
	self:NPRepositionTargetBoxes()
end

function Chronometer:UNIT_AURA()
	-- Nampower's ClassicAPI-enhanced UNIT_AURA passes the unit token as arg1.
	if arg1 == "player" or arg1 == "target" then
		self:NPPollUnit(arg1)
	end
end

function Chronometer:PLAYER_TARGET_CHANGED()
	self:NPPollUnit("target")
end

function Chronometer:UNIT_DIED()
	if not self.db.profile.fadeonkill then return end
	local guid = arg1
	if not guid then return end
	for i = 20, 1, -1 do
		if self.bars[i].id and self.bars[i].guid == guid then
			self:SetCandyBarFade(self.bars[i].id, 0.5, true)
			self:StopCandyBar(self.bars[i].id)
			self:ReallyStopBar(self.bars[i].id)
		end
	end
	for key, info in pairs(self.npAuraTracked or {}) do
		if info.guid == guid then self.npAuraTracked[key] = nil end
	end
	if self.npTargetGroups and self.npTargetGroups[guid] then
		self:NPResizeOrReleaseTargetBox(guid)
	end
end