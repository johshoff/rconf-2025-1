{$A+,B-,D+,E-,F-,G+,I-,L+,N-,O+,P-,Q-,R-,S-,T-,V+,X+,Y+}
{$M 32000,0,655360}

unit ymse;

Interface

procedure Line(seg: word ;x1, y1, x2, y2 : integer; color : byte);    { Mark Feldman }
procedure VerLine(segg:word; x,y1,y2:word; col:byte);                 { J }

Implementation

procedure Line(seg: word; x1, y1, x2, y2 : integer; color : byte);
var i, deltax, deltay, numpixels,
    d, dinc1, dinc2,
    x, xinc1, xinc2,
    y, yinc1, yinc2 : integer;
begin

  { Calculate deltax and deltay for initialisation }
  deltax := abs(x2 - x1);
  deltay := abs(y2 - y1);

  { Initialize all vars based on which is the independent variable }
  if deltax >= deltay then
    begin

      { x is independent variable }
      numpixels := deltax + 1;
      d := (2 * deltay) - deltax;
      dinc1 := deltay Shl 1;
      dinc2 := (deltay - deltax) shl 1;
      xinc1 := 1;
      xinc2 := 1;
      yinc1 := 0;
      yinc2 := 1;
    end
  else
    begin

      { y is independent variable }
      numpixels := deltay + 1;
      d := (2 * deltax) - deltay;
      dinc1 := deltax Shl 1;
      dinc2 := (deltax - deltay) shl 1;
      xinc1 := 0;
      xinc2 := 1;
      yinc1 := 1;
      yinc2 := 1;
    end;

  { Make sure x and y move in the right directions }
  if x1 > x2 then
    begin
      xinc1 := - xinc1;
      xinc2 := - xinc2;
    end;
  if y1 > y2 then
    begin
      yinc1 := - yinc1;
      yinc2 := - yinc2;
    end;

  { Start drawing at <x1, y1> }
  x := x1;
  y := y1;

  { Draw the pixels }
  for i := 1 to numpixels do
    begin
      if (x>=0)and(x<=319)and(y>=0)and(y<=199) then Mem[seg:x+y*320]:=color;
      if d < 0 then
        begin
          d := d + dinc1;
          x := x + xinc1;
          y := y + yinc1;
        end
      else
        begin
          d := d + dinc2;
          x := x + xinc2;
          y := y + yinc2;
        end;
    end;
end;

procedure VerLine(segg:word; x,y1,y2:word; col:byte); assembler;
asm
   mov   cx,y2
   sub   cx,y1
   inc   cx
   mov   es,segg
   mov   ax,y1
   shl   ax,6
   mov   di,ax
   shl   ax,2
   add   di,ax
   add   di,x
   mov   al,col
@1:mov   [es:di],al
   add   di,320
   dec   cx
   jnz   @1
end;

end.


