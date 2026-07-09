class_name XBOX
extends Node

##Um plugin com funções essenciais para o processo de Porting.

##Variável que contém a instância do Usuário logado no momento.
static var xboxUser

##Relação dos achievements [code]false[/code] indicando um achievement ainda não obtido e [code]true[/code] indicando um achievement obtido.
var _achievements : Dictionary = {
	"1":false, 
	"2":false, 
	"3":false, 
	"4":false, 
	"5":false,
	"6":false, 
	"7":false, 
	"8":false, 
	"9":false, 
	"10":false,
	"11":false, 
	"12":false, 
	"13":false, 
	"14":false, 
	"15":false
}

var _validation_queue : Array = []








#LEMBRETE: TESTES A FAZER:
#CHECAR SE A SEGUNDA LINHA DO READY É MESMO NECESSÁRIA
#CHECAR SE O PRINT NO SIGN_IN_USER_SILENTLY PRINTA CORRETAMENTE
#APAGAR, CASO NECESSÁRIO, A FUNÇÃO VALIDATE_ACHIEVEMENTS







func _ready() -> void:
	pass
	#GDK.user_added.connect(_user_output)
	#_validate_achievements()

#region Manage User Login
##Função que loga o usuário e atribui a instância da conexão à [member xboxUser].
##[br]
##Exemplo de uso:
##[codeblock]
##func _ready() -> void:
##    GLOBAL.clear_all_globals()
##    await XBOX.xbox_init()
##
##    #Resto da lógica de preparação da cena
##[/codeblock]
##
##[b]Nota:[/b] Recomenda-se que esta função seja chamada na cena onde são carregados os dados salvos do jogador.
func xbox_init() -> void:
	_sign_in_user_silently()
	await get_tree().create_timer(0.5).timeout
	_load_achievements_status()
	await get_tree().create_timer(0.5).timeout
	_start_achievement_validation()

func _sign_in_user_silently() -> void:
	GDKUser.add(GDKUser.USERADD_ADD_DEFAULT_USER_SILENTLY, _user_output)
	await GDK.user_added
	print("user was added")

func _user_output(new_user) -> void:
	xboxUser = new_user
#endregion

#region Manage User Achievements
##Concede ao jogador o achievement de índice [param idx].
##[br]Exemplo de uso:
##[codeblock]
##func _process(delta: float) -> void:
##    if player.coins > 10:
##        XBOX.set_achievement("1")
##[/codeblock]
func set_achievement(idx : String) -> void:
	if _achievements[idx] == true:
		return

	if xboxUser == null:
		_sign_in_user_silently()
	elif xboxUser.get_state() != 0:
		_sign_in_user_silently()

	var error = GDKAchievement.update_achievement(idx, 100, _update_achievements_callable)
	if error != OK and not idx in _validation_queue:
		_validation_queue.append(idx)
	elif error == OK:
		_achievements[idx] = true

	_save_achievements_status()

func _update_achievements_callable(error):
	print(error)

func _start_achievement_validation() -> void:
	for achievement in _validation_queue:
		var error = GDKAchievement.update_achievement(achievement, 100, _update_achievements_callable)
		if error == OK:
			_validation_queue.erase(achievement)
			_achievements[achievement] = true
			_save_achievements_status()
		await get_tree().create_timer(5.0).timeout

	await get_tree().create_timer(30.0).timeout
	_start_achievement_validation()
#endregion

##region Manage Validating User Achievements
#func _validate_achievements() -> void:
	#for element in achievements:
		#_current_achievement_validation = element
		#if achievements[element] == true:
			#GDKAchievement.get_achievement(element, _get_achievement_callable)
#
#func _get_achievement_callable(result) -> void:
	#print(result)
	##if result.size() <= 0:
		##GDKAchievement.update_achievement(_current_achievement_validation, 100, _update_achievements_callable)
##endregion

#region Process and Utilities
func _process(delta: float) -> void:
	DebugOverlay.debug_print("xboxUser", xboxUser)

	if xboxUser != null:
		DebugOverlay.debug_print("xboxUserState", xboxUser.get_state())

	var parsed_achievements = ""
	for element in _achievements:
		parsed_achievements += "\n" + element + ": " + str(_achievements[element])
	DebugOverlay.debug_print("achievements", parsed_achievements)

##Retorna a situação atual da instância de conexão presente em xboxUser (logado ou deslogado).
##[br]Exemplo de uso:
##[codeblock]
##func _ready() -> void:
##...
###Globais reiniciadas e xbox_init acima
##
##    if XBOX.is_user_logged_in:
##       if GameSaver.save_exists():
##            SAVEMANAGER.save_game()
##        else:
##            SAVEMANAGER.load_game()
##
####Resto da lógica de preparação da cena
##...
func is_user_logged_in() -> bool:
	if xboxUser == null:
		return false
	elif xboxUser.get_state() != 0:
		return false
	else:
		return true

func _save_achievements_status() -> void:
	var configFileInstance = ConfigFile.new()

	configFileInstance.set_value("achievements", "values", _achievements)
	configFileInstance.set_value("achievements", "queue", _validation_queue)

	var error = configFileInstance.save_encrypted_pass("user://achievements.cfg", "MadDev")

	if error != OK:
		push_warning("NÃO FOI POSSíVEL SALVAR OS ACHIEVEMENTS.")

func _load_achievements_status() -> void:
	if !FileAccess.file_exists("user://achievements.cfg"):
		return
	var configFileInstance = ConfigFile.new()

	var error = configFileInstance.load_encrypted_pass("user://achievements.cfg", "MadDev")
	if error != OK:
		push_warning("NÃO FOI POSSíVEL CARREGAR OS ACHIEVEMENTS.")
		return

	_achievements = configFileInstance.get_value("achievements", "values")
	_validation_queue = configFileInstance.get_value("achievements", "queue")
#endregion
