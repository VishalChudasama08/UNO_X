////////////////////////////////////////////////////////////
// SOUND
////////////////////////////////////////////////////////////
var enableDesktopSound = true; //sound for dekstop
var enableMobileSound = true; //sound for mobile and tablet

var soundOn;
var soundMute = false;
var musicMute = false;

$.sound = {};
var soundID = 0;
var soundPushArr = [];
var soundLoopPushArr = [];
var musicPushArr = [];
var audioUnlocked = false;
var pendingMusicLoop = null;

function isAudioAllowed(){
	if(audioUnlocked){
		return true;
	}
	if(typeof createjs !== 'undefined' && createjs.WebAudioPlugin && createjs.WebAudioPlugin.context && createjs.WebAudioPlugin.context.state === "running"){
		audioUnlocked = true;
		return true;
	}
	return false;
}

(function(){
	var unlockAudio = function(){
		audioUnlocked = true;
		try {
			if(typeof createjs !== 'undefined' && createjs.WebAudioPlugin && createjs.WebAudioPlugin.context && createjs.WebAudioPlugin.context.state === "suspended"){
				createjs.WebAudioPlugin.context.resume();
			}
		} catch (e) {}
		if(pendingMusicLoop && soundOn && !musicMute){
			var queuedMusic = pendingMusicLoop;
			pendingMusicLoop = null;
			playMusicLoop(queuedMusic);
		}
		window.removeEventListener("pointerdown", unlockAudio, true);
		window.removeEventListener("touchstart", unlockAudio, true);
		window.removeEventListener("click", unlockAudio, true);
		window.removeEventListener("keydown", unlockAudio, true);
	};
	window.addEventListener("pointerdown", unlockAudio, true);
	window.addEventListener("touchstart", unlockAudio, true);
	window.addEventListener("click", unlockAudio, true);
	window.addEventListener("keydown", unlockAudio, true);
})();

function playSound(soundName, vol){
	if(soundOn && isAudioAllowed()){
		var thisSoundID = soundID;
		soundPushArr.push(thisSoundID);
		soundID++;

		var defaultVol = vol == undefined ? 1 : vol;
		$.sound[thisSoundID] = createjs.Sound.play(soundName);
		$.sound[thisSoundID].defaultVol = defaultVol;
		setSoundVolume(thisSoundID);
		
		$.sound[thisSoundID].removeAllEventListeners();
		$.sound[thisSoundID].addEventListener ("complete", function() {
			var removeSoundIndex = soundPushArr.indexOf(thisSoundID);
			if(removeSoundIndex != -1){
				soundPushArr.splice(removeSoundIndex, 1);
			}
		});
	}
}

function playSoundLoop(soundName){
	if(soundOn){
		if($.sound[soundName]==null){
			soundLoopPushArr.push(soundName);

			$.sound[soundName] = createjs.Sound.play(soundName);
			$.sound[soundName].defaultVol = 1;
			setSoundLoopVolume(soundName);

			$.sound[soundName].removeAllEventListeners();
			$.sound[soundName].addEventListener ("complete", function() {
				$.sound[soundName].play();
			});
		}
	}
}

function toggleSoundLoop(soundName, con){
	if(soundOn){
		if($.sound[soundName]!=null){
			if(con){
				$.sound[soundName].play();
			}else{
				$.sound[soundName].paused = true;
			}
		}
	}
}

function stopSoundLoop(soundName){
	if(soundOn){
		if($.sound[soundName]!=null){
			$.sound[soundName].stop();
			$.sound[soundName]=null;

			var soundLoopIndex = soundLoopPushArr.indexOf(soundName);
			if(soundLoopIndex != -1){
				soundLoopPushArr.splice(soundLoopIndex, 1);
			}
		}
	}
}

function playMusicLoop(soundName){
	if(soundOn){
		if(!isAudioAllowed()){
			pendingMusicLoop = soundName;
			return;
		}
		if($.sound[soundName]==null){
			musicPushArr.push(soundName);

			$.sound[soundName] = createjs.Sound.play(soundName);
			$.sound[soundName].defaultVol = 1;
			setMusicVolume(soundName);

			$.sound[soundName].removeAllEventListeners();
			$.sound[soundName].addEventListener ("complete", function() {
				$.sound[soundName].play();
			});
		}
	}
}

function toggleMusicLoop(soundName, con){
	if(soundOn){
		if($.sound[soundName]!=null){
			if(con){
				$.sound[soundName].play();
			}else{
				$.sound[soundName].paused = true;
			}
		}
	}
}

function stopMusicLoop(soundName){
	if(soundOn){
		if($.sound[soundName]!=null){
			$.sound[soundName].stop();
			$.sound[soundName]=null;

			var soundLoopIndex = musicPushArr.indexOf(soundName);
			if(soundLoopIndex != -1){
				musicPushArr.splice(soundLoopIndex, 1);
			}
		}
	}
}

function stopSound(){
	createjs.Sound.stop();
}

function toggleSoundInMute(con){
	if(soundOn){
		soundMute = con;
		for(var n=0; n<soundPushArr.length; n++){
			setSoundVolume(soundPushArr[n]);
		}
		for(var n=0; n<soundLoopPushArr.length; n++){
			setSoundLoopVolume(soundLoopPushArr[n]);
		}
		setAudioVolume();
	}
}

function toggleMusicInMute(con){
	if(soundOn){
		musicMute = con;
		for(var n=0; n<musicPushArr.length; n++){
			setMusicVolume(musicPushArr[n]);
		}
	}
}

function setSoundVolume(id, vol){
	if(soundOn){
		var soundIndex = soundPushArr.indexOf(id);
		if(soundIndex != -1){
			var defaultVol = vol == undefined ? $.sound[soundPushArr[soundIndex]].defaultVol : vol;
			var volume = soundMute == false ? defaultVol : 0;
			$.sound[soundPushArr[soundIndex]].volume = volume;
			$.sound[soundPushArr[soundIndex]].defaultVol = defaultVol;
		}
	}
}

function setSoundLoopVolume(soundLoop, vol){
	if(soundOn){
		var soundLoopIndex = soundLoopPushArr.indexOf(soundLoop);
		if(soundLoopIndex != -1){
			var defaultVol = vol == undefined ? $.sound[soundLoopPushArr[soundLoopIndex]].defaultVol : vol;
			var volume = soundMute == false ? defaultVol : 0;
			$.sound[soundLoopPushArr[soundLoopIndex]].volume = volume;
			$.sound[soundLoopPushArr[soundLoopIndex]].defaultVol = defaultVol;
		}
	}
}

function setMusicVolume(soundLoop, vol){
	if(soundOn){
		var musicIndex = musicPushArr.indexOf(soundLoop);
		if(musicIndex != -1){
			var defaultVol = vol == undefined ? $.sound[musicPushArr[musicIndex]].defaultVol : vol;
			var volume = musicMute == false ? defaultVol : 0;
			$.sound[musicPushArr[musicIndex]].volume = volume;
			$.sound[musicPushArr[musicIndex]].defaultVol = defaultVol;
		}
	}
}

/*!
 * 
 * PLAY AUDIO - This is the function that runs to play questiona and answer audio
 * 
 */
var audioFile = null;
function playAudio(audioName, callback){
	if(soundOn){
		if(audioFile==null){
			audioFile = createjs.Sound.play(audioName);
			setAudioVolume();

			audioFile.removeAllEventListeners();
			audioFile.addEventListener ("complete", function(event) {
				audioFile = null;
				
				if (typeof callback == "function")
					callback();
			});
		}
	}
}

function stopAudio(){
	if(soundOn){
		if(audioFile != null){
			audioFile.stop();
			audioFile = null;
		}
	}
}

function setAudioVolume(){
	if(soundOn){
		if(audioFile != null){
			var volume = soundMute == false ? 1 : 0;
			audioFile.volume = volume;
		}
	}
}