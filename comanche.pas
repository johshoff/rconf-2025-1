{$N+}

uses Crt, Ymse;

const
 maxRow = 199;
type
 ByteArray = Array [0..1023] of Byte;
 PByteArray = ^ByteArray;
var
 datFile: File;
 colorMap: Array [0..1023] of PByteArray;
 heightMap: Array [0..1023] of PByteArray;
 y,x: word;
 px,py: word;
 pa: single;
 dx,dy:single;
 fx,fy,fdestx,fdesty,fdx,fdy: single;
 rx,ry,rdx,rdy: single;
 c,h,d: byte;
 hs: integer;
begin

 for y:=0 to maxRow do begin
  GetMem(colorMap[y], 1024);
  GetMem(heightMap[y], 1024);
 end;

 assign(datFile, 'color.dat');
 reset(datFile, 1);
 {1024x1024}
 for y:=0 to maxRow do
  blockread(datFile, colorMap[y]^, 1024);

 assign(datFile, 'height.dat');
 reset(datFile, 1);
 for y:=0 to maxRow do
  blockread(datFile, heightMap[y]^, 1024);

 asm
  mov ax,0013h
  int 10h
 end;

 assign(datFile, 'color.pal');
 reset(datFile, 1);
 port[$3c8]:=0;
 for y:=0 to 768-1 do begin
  blockread(datFile, x, 1);
  port[$3c9]:=x shr 2;
 end;

 for y:=0 to 199 do
  move(colorMap[y]^, mem[segA000:y*320], 320);

 px:=225; py:=10; pa:=1.44;

 mem[segA000:round(px)+round(py)*320]:=0;
 dx:=cos(pa);
 dy:=sin(pa);
 mem[segA000:round(px+dx*50)+round(py+dy*50)*320]:=255;
 line(segA000, px, py, round(px+dx*50+dy*40), round(py+dy*50-dx*40), 255);
 line(segA000, px, py, round(px+dx*50-dy*40), round(py+dy*50+dx*40), 255);

 fx:=px+dx*50+dy*40;
 fy:=py+dy*50-dx*40;
 fdestx:=px+dx*50-dy*40;
 fdesty:=py+dy*50+dx*40;
 fdx:=(fdestx-fx)/320;
 fdy:=(fdesty-fy)/320;

 for x:=0 to 319 do begin
  rx:=fx;
  ry:=fy;
  rdx:=(px-fx)/50;
  rdy:=(py-fy)/50;
  verline(segA000, x, 0, 200, 200);
  for d:=50 downto 1 do begin
   c:=colorMap[round(ry)]^[round(rx)];
   h:=heightMap[round(ry)]^[round(rx)];
   hs:=160-(50*(h-10)) div d;
   if hs<0 then hs:=0;
   if hs>199 then hs:=199;
   verline(segA000, x, hs, 200, c);
   rx:=rx+rdx;
   ry:=ry+rdy;
  end;
  fx:=fx+fdx;
  fy:=fy+fdy;
 end;

 readkey;
end.
