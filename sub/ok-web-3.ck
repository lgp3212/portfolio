//-----------------------------------------------------------------------------
// name: ok-web-3.ck  (web copy of ok.ck with only the first 3 faces, for code.html)
// 
// author: 
           // coded by lindsey pietrewicz
           
           // also coded by 
           // Ge Wang (https://ccrma.stanford.edu/~ge/)
//         Andrew Zhu Aday (https://ccrma.stanford.edu/~azaday/)
//         Kunwoo Kim (https://https://kunwookim.com/)

           // thank you 
           
// date: Fall 2026


public class Visualizer {
//Machine.add( me.dir() + "vocie.ck" ); // connect to soundscript
adc => Gain input; // web: visitor's mic (desktop version listens to dac)
GG.scene().backgroundColor(@(1, 1, 1));//white
GG.outputPass().tonemap(OutputPass.ToneMap_None); // web: default tonemap turns white into grey, page is white

// defining globals 


// lets see how this goes .. wrapping entire assignment into a class 



// for frequency bucketing 
[100.0, 150.0, 200.0, 250.0, 300.0]    @=> float LOW_FREQS[];   
[600.0, 800.0, 1000.0] @=> float MID_FREQS[]; 
[1300.0, 1500.0, 2000.0, 2600.0, 3200.0] @=> float HIGH_FREQS[];

1024 => int WINDOW_SIZE; // window
2 => float WAVEFORM_Y; // ypos 
-2.5 => float SPECTRUM_Y; // ypos
10 => float DISPLAY_WIDTH; // width of waveform and spec display

-4.5 => float HAIR_RATIO; // need ratio, image isnt square (hairs are very skinny!)

// disclaimer - this var started out as a cube and i never changed the name
// cubes = hairs
60 => int NUM_CUBES; // want many cubes across the screen
// web: only draw the first 3 faces (5 hairs each). spacing and spectrum sampling below
// still come from NUM_CUBES, so these 3 sit and react exactly like in the full version
15 => int NUM_SHOWN;
DISPLAY_WIDTH / NUM_CUBES => float SPACING; // for even spacing of visuals
WINDOW_SIZE / NUM_CUBES => int STEP; // for sampling along of spectrum

// definitions, inits
GPlane cubes[NUM_SHOWN]; // hairs
GPlane img[(NUM_SHOWN/5)]; // faces of guy
GPlane write[(NUM_SHOWN/5)]; // writing underneath guy
GCircle circ[(NUM_SHOWN/5)]; // circle to block overflow into face

// big rectangle to block hairs in negative direction.. white so goes undercover
FlatMaterial whiteMat; // whitemat to color blocker so it doesnt get shadowed!
whiteMat.color( @(1, 1, 1) );

GCube blocker;
blocker.pos(@(0,-3.5,0.01)); // same z axis pos .. want to hide residual hairs 
blocker.sca(@(12,6,0.01)); 
blocker.mat(whiteMat);
blocker --> GG.scene();

GPlane quiet; // for my watermark :) 

// loading textures .. so many 
// blend.ck influence

Texture.load(me.dir() +"download.png") @=> Texture tex; // hair
FlatMaterial mat;
mat.colorMap(tex);
mat.transparent(true);

// FACES (4)
Texture.load(me.dir() +"face1_transparent.png") @=> Texture tex2; // face of guy

Texture.load(me.dir() +"IMG_7098.jpeg") @=> Texture tex3;
FlatMaterial mat3;
mat3.colorMap(tex3);
mat3.transparent(true);

Texture.load(me.dir() +"face2_transparent.png") @=> Texture tex5;
Texture.load(me.dir() +"face3_transparent.png") @=> Texture tex6;
Texture.load(me.dir() +"face4_transparent.png") @=> Texture tex7;


// TEXT (4)
// insert texture for text for noise
Texture.load(me.dir() +"caption_noisy.png") @=> Texture noisetex;

// insert texture for text for high
Texture.load(me.dir() +"caption_high.png") @=> Texture hightex;

// instert nothin
Texture.load(me.dir() +"caption_allcrossed.png") @=> Texture blanktex;
FlatMaterial blankmat;
blankmat.colorMap(blanktex);
blankmat.transparent(true);

// insert ty
Texture.load(me.dir() +"caption_thanks.png") @=> Texture thankstex;
FlatMaterial thanksmat;
thanksmat.colorMap(thankstex);
thanksmat.transparent(true);

// watermark 
quiet --> GG.scene(); // adding 2 scene 
quiet.mat(mat3); // impose on quieit image
quiet.sca(@(3,-2,2));
quiet.pos(@(-3.9,2.2,0)); // hardcoded pksoitioning 

// window title
//GWindow.title( "sndpeek" ); // web: page owns the title
// uncomment to fullscreen
//GWindow.fullscreen(); // web: canvas size comes from CSS
// position camera
//GG.scene().camera().posZ(8.0);

// waveform renderer
GLines waveform --> GG.scene(); waveform.width(.01);
GLines waveforms[NUM_SHOWN/5];
// translate up
waveform.color( @(0, 0, 0) );
waveform.width( .02 );
waveform.pos( @(10, -10, 0.05) );

// accumulate samples from mic
input => Flip accum => blackhole;
// take the FFT
input => PoleZero dcbloke => FFT fft => blackhole;
// set DC blocker
.95 => dcbloke.blockZero;
// set size of flip
WINDOW_SIZE => accum.size;
// set window type and size
Windowing.hann(WINDOW_SIZE) => fft.window;
// set FFT size (will automatically zero pad)
WINDOW_SIZE*2 => fft.size;
// get a reference for our window for visual tapering of the waveform
Windowing.hann(WINDOW_SIZE) @=> float window[];

// sample array
float samples[0];
// FFT response
complex response[0];
// a vector to hold positions
vec2 positions[WINDOW_SIZE];

FlatMaterial faceMats[NUM_SHOWN/5];   // each face gets its own material
FlatMaterial writingMats[NUM_SHOWN/5];   // each writing gets its own material

// empty slots, will update l8r
Texture @ history[NUM_SHOWN/5];    
Texture @ writing_history[NUM_SHOWN/5];      

-DISPLAY_WIDTH/2 => float x; // storing left edge of screen

// ok... after all that..
// time to actually set up the screen
for(0 => int i; i < NUM_SHOWN; i++)
{
    if (i % 5 == 0) { // since each bot has 5 hairs, want them every 5 for alignment
        img[i/5] --> GG.scene(); // 2 scene 
        img[i/5].pos(@(x+0.3, -0.5, 0.02)); // CHANGE IMG POSITION fine tune eek so mcuh hard coding
        img[i/5].sca(@(1,-1,1)); // for some reason was upside down, fixing here 
        
        write[i/5] --> GG.scene(); // 2 scene 
        write[i/5].pos(@(x+0.3, -1.5, 0.02)); // CHANGE IMG POSITION fine tune eek so mcuh hard coding
        write[i/5].sca(@(1,-1,1)); // for some reason was upside down, fixing here 
        
        waveforms[i/5] --> GG.scene(); // initializing mini waveform scribble
        waveforms[i/5].width(.015); // hardcode, tested vals till this looked right
        waveforms[i/5].color( @(0, 0, 0) );
        waveforms[i/5].pos( @(x+0.26, -1.49, 0.05) ); // same here   
        
        faceMats[i/5].colorMap(tex2); // init w tex2
        writingMats[i/5].colorMap(blanktex);  // init w blanktex
        
        img[i/5].mat(faceMats[i/5]); // add corresponding facemap
        write[i/5].mat(writingMats[i/5]); // and writing 
        
        tex2 @=> history[i/5];  // update slot in history
        
        // a bit complicated, but wanted to put circles btwn face and hair
        // so it only looked like hair was shooting UP, not thru the face 
        circ[i/5] --> GG.scene();
        circ[i/5].mat(whiteMat);  
        circ[i/5].pos( @(x+0.3, -0.5, 0.01) );  // positionhard code
        circ[i/5].sca( @(0.5, 0.5, 1) );    // size
        circ[i/5].color( @(1, 1, 1) );      // white
    }
    
    // 60 hairs going on!!!! 
    cubes[i] --> GG.scene(); // cubes are the hairs, this was og code shouldve changed var name oops
    cubes[i].mat(mat);  // putting image on cube
    
    cubes[i].pos( @(x, 0, 0) ); // init
    SPACING +=> x;  // add spacing to x, recall x is starting from left side of screen 
}


// keyboard controls and getting audio from dac
fun void kbListener()
{
    SndBuf buf => dac;
    .0 => buf.gain;
    "special:dope" => buf.read;
    while (true) {
        GG.nextFrame() => now;
        if (UI.isKeyPressed(UI_Key.Space, false)) {
            .3 => buf.gain;
            0 => buf.pos;
        }
    }
} 
spork ~ kbListener();

// map audio buffer to 3D positions
fun void map2waveform( float in[], vec2 out[] )
{
    if( in.size() != out.size() )
    {
        <<< "size mismatch in map2waveform()", "" >>>;
        return;
    }
    
    // mapping to xyz coordinate
    int i;
    DISPLAY_WIDTH => float width;
    for( auto s : in )
    {
        // space evenly in X
        -width/2 + width/WINDOW_SIZE*i => out[i].x;
        // map y, using window function to taper the ends
        s*2 * window[i] => out[i].y;
        // increment
        i++;
    }
}

fun void faceLoop(vec2 out[]){
    while(true) {
        pickface(out) @=> Texture facewrite[]; // pickface returns array 
        facewrite[0] @=> Texture @ face; // first item for face
        facewrite[1] @=> Texture @ writing; // second item for writing 
        
        for(history.size()-1=> int f; f > 0; f--) { // right shifting all faces, this is my "time" log
            history[f-1] @=> history[f]; // history
            writing_history[f-1] @=> writing_history[f]; // and writing history 
        }
        face @=> history[0]; // newest enters left
        writing @=> writing_history[0]; // yup same here 
        
        // now update 
        for(int f; f< history.size(); f++) { // apply updated mats to faces
            writingMats[f].colorMap(writing_history[f]); // pull from write hitory
            faceMats[f].colorMap(history[f]); // pull from face history
        }
        0.5::second => now; // wait

    }
}
spork ~ faceLoop(positions); // SPORK


// map FFT output to 3D positions
fun void map2spectrum( complex in[], vec2 out[] )
{
    if( in.size() != out.size() )
    {
        <<< "size mismatch in map2spectrum()", "" >>>;
        return;
    }
    // mapping to xyz coordinate
    int i;
    DISPLAY_WIDTH => float width;
    for( auto s : in )
    {
        // space evenly in X
        -width/2 + width/WINDOW_SIZE*i => out[i].x;
        // map frequency bin magnitide in Y        
        5 * Math.sqrt( (s$polar).mag * 25 ) => out[i].y;
        // increment
        i++;
    }
}

fun int hzbin(float hz) // convert given hz to a bin, for face det 
{
    44100.0 => float sr; // sr 
    return (hz * fft.size() /sr) $ int; // cast as int for array index, need l8r
}

fun float tk_avg(vec2 out[], float freqs[]) { // take average func 
    0.0 => float sum; // init 
    for (auto freq:freqs) { // for freq in freqs ..
        out[hzbin(freq)].y +=> sum; // get freq at hzbin, add to sum.. 
    }
    return sum/freqs.size(); // and average 

}

fun Texture[] pickface(vec2 out[]) // takes pos of spectrum and maps to face
{
    tk_avg(out,LOW_FREQS) => float low_strength;    // bass note
    tk_avg(out,MID_FREQS) => float mid_strength;    // middle of a voice
    tk_avg(out,HIGH_FREQS) => float high_strength;   // high
    
    (low_strength + mid_strength + high_strength) / 3 => float mean;
    
    // LOTS OF HARDCODING
    // these numbers may seem crazy and random but these took hours of fine tuning 
   
    if( low_strength + mid_strength + high_strength < 0.2 ) return [tex7, thankstex]; // silence or near silence
    
    if( high_strength > low_strength && high_strength > mid_strength ) return [tex6,hightex];// blackout, too high

    
    // check for distr of noise: look at diff between all,s ee if its spread well
    Math.sqrt((Math.pow(low_strength-mean,2) + Math.pow(mid_strength-mean, 2) + Math.pow(high_strength-mean,2))/3) => float sd;
    sd/mean => float vari; // seeing spread so that i can see how much diff buckets vary .. dictator of noise
    
    if(vari < 0.5) return[tex5, noisetex];
    
    // otherwise, blanktex
    else return [tex2,blanktex];
    
}

// do audio stuff
fun void doAudio()
{
    while( true )
    {
        // upchuck to process accum
        accum.upchuck();
        // get the last window size samples (waveform)
        accum.output( samples );
        // upchuck to take FFT, get magnitude reposne
        fft.upchuck();
        // get spectrum (as complex values)
        fft.spectrum( response );
        // jump by samples
        WINDOW_SIZE::samp/2 => now;
    }
}
spork ~ doAudio();

fun void updatewv(vec2 wave[]) {
    // waveform implementation!!! 
    // want wave to be "scribble" and show up during noise .. which is most of the time
    for(int f; f< waveforms.size(); f++) {
        if(writing_history[f] == noisetex) // i only want wv strikethrough when its noisy
        {
            // make waveform 
            waveforms[f].positions(wave); 
            waveforms[f].width(.2);  
            waveforms[f].sca(@(0.07, 0.1, 1)); // move waveform to be perfectly positioned scribble
        }
        else waveforms[f].sca( @(0, 0, 0) ); // DISAPPEAR!
    }
}


fun void updateSquares( vec2 out[] )
// crazy crazy function with so much hardcoding -- i tested this pixel by pixel 
// goal of this fucntion is to get the hairs in place on the head
// they are a diff texture than the face

{
    for(int k; k < NUM_SHOWN; k++) // for each cube/hair 
    {
        k/5 => int faceNUM; // int div 5 for face index                    
        faceNUM * SPACING * 5.01 => float shift; 
        // a bit confused why 5.01 worked well here, tested a bunch of numbers
        // 5 is more intuitive to me but i think spacing is a bit off bc of z axis 
        
        out[k*STEP] => vec2 p; // same vector as out, but this time downsampled to step positions!
        // goal is to look along steps 
        
        0 => int zpos; // for fast changin 

        // why 0.83 -- idk i tested a bunch until i got a good alignment
        // why 1.2 -- dont want it to grow so much it jumps over the other side
        0.05 * HAIR_RATIO * (0.83 + 1.2*p.y) => float h;   // resting length + sound 
        
        // hardcode of the century this took so long 
        if((k%5) == 0) { // first hair on evry head
            6 * h => h;
            cubes[k].sca(@(-0.05, h, 1));
            cubes[k].pos(@(-5.1 + shift, -0.10, zpos));
            cubes[k].rotZ( 0.65);
        }
        
        if((k%5) == 1) { // second hair on every head
            6 * h => h;
            cubes[k].sca(@(-0.03, h, 1));
            cubes[k].pos(@(-4.86 + shift, -0.01, zpos)); 
            cubes[k].rotZ(0.3);

        }
        
        if((k%5) == 2) { // thurd hair on every head
            6 * h => h;
            cubes[k].sca(@(-0.03, h, 1));
            cubes[k].pos(@(-4.61 + shift, -0.01, zpos)); 
            cubes[k].rotZ(-0.2);
        }
        
        if((k%5) == 3) { // fourth hair on every head
            6 * h => h;
            cubes[k].sca(@(-0.04, h, 1));
            cubes[k].pos(@(-4.40 + shift, -0.03, zpos)); 
            cubes[k].rotZ(-0.66);
        }
        
        if((k%5) == 4) { // fifth hair on every head
            6 * h => h;
            cubes[k].sca(@(-0.03, h, 1));
            cubes[k].pos(@(-4.27 + shift, -0.15, zpos));  
            cubes[k].rotZ(-0.95);
        }
        if (k > (NUM_CUBES-6)) { // want last guy to have no spikes, normal to show off og drawing 
            cubes[k].sca(@(0, 0, zpos));   
        }
    }
}

// graphics render loop
// YES IM DONE 
//5::second=> now;
fun void runvis() {
while( true )
{//
    // map to interleaved format
    map2waveform( samples, positions );
    // set the mesh position
    waveform.positions( positions );
    updatewv(positions);
    // map to spectrum display
    map2spectrum( response, positions );
    updateSquares( positions );
    // next graphics frame
    GG.nextFrame() => now;
}
}

fun void destroy() { //new func, get everything to detach
    blocker.detach();
    quiet.detach();
    waveform.detach();
    for (int i; i < NUM_SHOWN; i++) {
        cubes[i].detach();
    }
    for (int i; i < NUM_SHOWN/5; i++) {
        img[i].detach();
        write[i].detach();
        waveforms[i].detach();
        circ[i].detach();
    }
}

}

// web: create it and run it. runvis() loops forever, which keeps this shred
// (and the shreds sporked inside Visualizer) alive
Visualizer vis;
vis.runvis();
