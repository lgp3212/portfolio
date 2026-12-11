NRev rev => dac;
.1 => rev.mix; // low reverb 

NRev rev2 => dac;
.8 => rev2.mix; // high reverb 

fun void addVoice(dur offset, float midi, dur note_dur, dur loop_dur) 
// adapted from music for airports code 
{
    BlowBotl tri => Envelope env => rev; // blow bottle voice 
    Std.mtof(midi) => tri.freq; 
    .8 => tri.gain;
    note_dur/2 => env.duration;
    
    offset => now;
    while (true) {
        tri.noteOn(1);
        env.keyOn();
        note_dur/2 => now;
        env.keyOff();
        note_dur/2 => now;
        tri.noteOff(1);
        (loop_dur - note_dur) => now;
    }
}

fun void addVoice2(dur offset, float midi, dur note_dur, dur loop_dur)
{ // second voice, sawosc 
    SawOsc tri => Envelope env => rev2;
    Std.mtof(midi) => tri.freq;
    .2 => tri.gain;
    note_dur/2 => env.duration; // also adapted from music4airports! :)
    
    offset => now;
    while (true) {
        env.keyOn();
        note_dur/2 => now;
        env.keyOff();
        note_dur/2 => now;
        (loop_dur - note_dur) => now;
    }
}

fun void addNoise(dur offset, dur note_dur) // addoing noise
{
    CNoise noise("pink") => dac; // pink noise for one
    0.3 => noise.gain;
    offset => now;
    note_dur => now;

}


fun void addSample(dur offset, string file, dur note_dur, dur loop_dur)
{
    SndBuf buf => Envelope env => rev; // adding samples from file
    me.dir() + file => buf.read;  
    1.3 => buf.gain; 
    note_dur/2 => env.duration;
    
    offset => now;
    while (true) {
        0 => buf.pos;
        env.keyOn();
        note_dur/2 => now;
        env.keyOff();
        note_dur/2 => now;
        (loop_dur - note_dur) => now;
    }
}


// notes: [bzz3, v1, v2, v5, whistle1, whistle2, bzz, bzz2]
fun void section(float n[]) {
    spork ~addSample(0::second, "guit.wav", 10::second, 15::second) @=> Shred guit1;
    spork ~addSample(3::second, "sr.wav", 2::second, 3::second) @=> Shred sr;
    spork ~addVoice(8::second, n[0], 1::second, 2::second) @=> Shred bzz3;
    spork ~addVoice(0::second, n[1], 1::second, 2::second) @=> Shred v1;
    spork ~addVoice(1.3::second, n[2], 5::second, 7::second) @=> Shred v2;
    spork ~addNoise(1::second, 3::second) @=> Shred v3;
    spork ~addNoise(0::second, 30::second) @=> Shred v4;
    spork ~addVoice(0::second, n[3], 5::second, 5::second) @=> Shred v5;
    spork ~addVoice(1::second, 68, 6::second, 6.5::second) @=> Shred v6;
    spork ~addSample(2::second, "ith.wav", 5::second, 7::second) @=> Shred ith;
    spork ~addSample(6::second, "guit.wav", 10::second, 30::second) @=> Shred guit2;
    spork ~addSample(4::second, "sr.wav", 2::second, 3::second) @=> Shred v7;
    spork ~addSample(13.5::second, "sr.wav", 2::second, 3::second) @=> Shred v8;

    spork ~addVoice(8::second, n[4], 0.25::second, 0.3::second) @=> Shred whistle1;
    spork ~addVoice(13::second, n[5], 0.25::second, 0.4::second) @=> Shred whistle2;
    spork ~addVoice(8::second, 91, 0.1::second, 0.15::second) @=> Shred whistle3;

    15::second => now;
    whistle1.exit();
    spork ~addVoice2(2::second, n[6], 8::second, 9::second) @=> Shred bzz;
    spork ~addVoice2(3::second, n[7], 1::second, 2::second) @=> Shred bzz2;

    10::second => now;
    bzz.exit(); 
    bzz2.exit(); 
    whistle2.exit(); 
    whistle3.exit();

    8::second => now;
    v5.exit(); 
    v6.exit(); 
    v7.exit(); 
    bzz3.exit(); 
    guit1.exit();

    5::second => now;
    spork ~addVoice(0::second, 68, 6::second, 6.5::second) @=> Shred v6b;
    v4.exit(); 
    sr.exit(); 
    ith.exit();

    6::second => now;
    v6b.exit(); 
    v1.exit(); 
    v2.exit(); 
    v8.exit();

    4::second => now;
    guit2.exit();
}

5::second => now;

// alternate the two versions
spork ~addVoice2(35::second, 44, 0.2::second, 0.4::second) @=> Shred pulse;
section([100.0, 68.0, 57.0, 60.0, 90.0, 88.0, 65.0, 64.0]);   // first version
2::second => now;
section([120.0, 71.0, 73.0, 66.0, 100.0, 95.0, 40.0, 45.0]);  // repeat but diff
pulse.exit();
eon => now;