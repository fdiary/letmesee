#!/usr/bin/env ruby
begin
  require 'letmesee.rb'
  l = LetMeSee::new
  if (l.type == 'gaiji_w') then
    l.gaiji_w(l.book, l.code)
  elsif (l.type == 'gaiji_n') then
    l.gaiji_n(l.book, l.code)
  end
rescue Exception
  print "Content-Type: text/plain\n\n"
  puts "#$! (#{$!.type})"
  puts ""
  puts $@.join( "\n" )
end
