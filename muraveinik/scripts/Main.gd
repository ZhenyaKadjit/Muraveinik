extends Control

@onready var food_label = $FoodLabel
@onready var ants_label = $AntsLabel
@onready var info_label = $InfoLabel
@onready var buy_ant_button = $BuyAntButton
@onready var upgrade_button = $UpgradeButton
@onready var anthill = $AntHill
@onready var income_timer = $IncomeTimer

var food := 0
var ants := 0
var click_power := 1

var ant_cost := 10
var upgrade_cost := 50
@onready var ants_container = $AntsContainer

var ant_visuals = []

func _ready():
	load_game()
	anthill.hill_clicked.connect(on_hill_clicked)
	buy_ant_button.pressed.connect(buy_ant)
	upgrade_button.pressed.connect(upgrade_click)
	income_timer.timeout.connect(generate_income)
	update_ui()

func _process(delta):
	for ant in ant_visuals:
		ant["angle"] += delta * ant["speed"]
		var pos = Vector2(
			cos(ant["angle"]),
			sin(ant["angle"])
		) * ant["radius"]
		
		ant["node"].position = Vector2(700, 430) + pos

func on_hill_clicked():
	food += click_power
	update_ui()

func spawn_ant_visual():    
	var ant = ColorRect.new()    
	ant.color = Color.BLACK   
	ant.size = Vector2(6, 6)    
	ants_container.add_child(ant)    
	ant_visuals.append(
		{        
			"node": ant,        
			"angle": randf() * TAU,        
			"speed": randf_range(0.5, 2.0),        
			"radius": randf_range(80, 170)    
		}
	)

func buy_ant():
	spawn_ant_visual()
	if food >= ant_cost:
		food -= ant_cost
		ants += 1
		ant_cost = int(ant_cost * 1.35) + 1
		
		update_ui()
		save_game()

func upgrade_click():
	if food >= upgrade_cost:
		food -= upgrade_cost
		click_power += 1
		
		upgrade_cost = int(upgrade_cost * 1.7)
		
		update_ui()
		save_game()

func generate_income():
	food += ants
	update_ui()

func update_ui():
	food_label.text = "Food: " + str(food)
	ants_label.text = "Ants: " + str(ants)
	
	info_label.text = (
		"Click Power: " + str(click_power)
		+ "\nFood/sec: " + str(ants)
	)
	
	buy_ant_button.text = "Buy Ant (" + str(ant_cost) + ")"
	upgrade_button.text = "Upgrade Click (" + str(upgrade_cost) + ")"

func save_game():
	var save_data = {
		"food": food,
		"ants": ants,
		"click_power": click_power,
		"ant_cost": ant_cost,
		"upgrade_cost": upgrade_cost
	}
	
	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(save_data))

func load_game():
	if not FileAccess.file_exists("user://save.json"):
		return
	
	var file = FileAccess.open("user://save.json", FileAccess.READ)
	var text = file.get_as_text()
	
	var data = JSON.parse_string(text)
	
	if data == null:
		return
	
	food = data.get("food", 0)
	ants = data.get("ants", 0)
	click_power = data.get("click_power", 1)
	ant_cost = data.get("ant_cost", 10)
	upgrade_cost = data.get("upgrade_cost", 50)
