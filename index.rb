#!/usr/bin/env ruby
begin
	require 'letmesee.rb'
	@cgi = CGI.new

	if @cgi.valid?( 'mode' ) then
		case @cgi.params['mode'][0]
			when 'menu', 'copyright'
			l = LetMeSee::new( @cgi, 'menu.rhtml' )
			when 'reference'
			l = LetMeSee::new( @cgi, 'reference.rhtml' )
			when 'search', 'exactsearch', 'endsearch'
			l = LetMeSee::new( @cgi, 'search.rhtml' )
			else
			l = LetMeSee::new( @cgi, 'help.rhtml' )
		end
	else
		l = LetMeSee::new( @cgi, 'help.rhtml' )
	end

	head = {
		'type' => 'text/html',
		'Vary' => 'User-Agent',
		'charset' => 'EUC-JP'
	}
	body = l.eval_rhtml
	head['Content-Length'] = body.size.to_s
	head['Pragma'] = 'no-cache'
	head['Cache-Control'] = 'no-cache'
	print @cgi.header( head )
	print body
rescue Exception
	print "Content-Type: text/plain\n\n"
	puts "#$! (#{$!.class})"
	puts ""
	puts $@.join( "\n" )
end
