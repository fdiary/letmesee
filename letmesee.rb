$KCODE = 'e'

require 'nkf'
require 'eb'
require 'cgi'
load 'config.rb'

LetMeSee_VERSION = '0.2.0'

# for HTML output
class String
  def html_output
    str = CGI.escapeHTML( self ).gsub(/\n/, '<br>')
    str = str.gsub(/\\&lt;/, '<').gsub(/\\&gt;/, '>').gsub(/\\&quot;/, '"')
    str = str.gsub(/<a dummy>(.+?)<\/a (.+?)>/){"<a #{$2}>#{$1}</a>"}
    return str
  end
end

# let me see...
class LetMeSee
  attr_reader :dictlist, :dict, :query, :type, :maxhit, :book, :page
  attr_reader :offset, :bookname, :bookpath, :bookdir

  def LetMeSee::version
    LetMeSee_VERSION
  end

  def version
    LetMeSee::version
  end

  def initialize
    @cgi = CGI::new
    @query = NKF.nkf('-e', @cgi['query'][0] || '')
    @dict = @cgi['dict']
    @type = @cgi['type'][0]
    @maxhit = @cgi['maxhit'][0].to_i
    @book = @cgi['book'][0].to_i
    @page = @cgi['page'][0].to_i
    @offset = @cgi['offset'][0].to_i
    @dictlist = $dictlist	# described in 'config.rb' file.
    @bookname = []		# eg. '¹­¼­±ñ¡¡Âè»ÍÈÇ'
    @bookpath = []		# eg. '/mnt/cdrom'
    @bookdir = []		# eg. 'koujien'
    @dictlist.each do |dictlist|
      b=EB::Book.new
      b.bind(dictlist)
      0.upto(b.subbook_count-1) do |i|
	@bookname.push(b.title(i))
	@bookpath.push(dictlist)
	@bookdir.push(b.directory(i))
      end
    end
  end

  def search (book)
    b = EB::Book.new
    b.bind(self.bookpath[book])
    b.hookset = self.hookset(book)
    0.upto(b.subbook_count-1) do |i|
      if (b.directory(i) == self.bookdir[book]) then
	b.set(i)
	items = b.send(type, query, maxhit ).uniq
	return items
      end
    end
  end

  def content (book, page, offset)
    b = EB::Book.new
    b.bind(self.bookpath[book])
    b.hookset = self.hookset(book)
    0.upto(b.subbook_count-1) do |i|
      if (b.directory(i) == self.bookdir[book]) then
	b.set(i)
	return b.content(EB::Position.new(page, offset))
      end
    end
  end

  def hookset (book)
    h = EB::Hookset.new
    h.register(EB::HOOK_BEGIN_EMPHASIS) do |eb2,argv|
      '\<strong\>'
    end
    h.register(EB::HOOK_END_EMPHASIS) do |eb2,argv|
      '\</strong\>'
    end
    h.register(EB::HOOK_BEGIN_SUBSCRIPT) do |eb2,argv|
      '\<sub\>'
    end
    h.register(EB::HOOK_END_SUBSCRIPT) do |eb2,argv|
      '\</sub\>'
    end
    h.register(EB::HOOK_BEGIN_SUPERSCRIPT) do |eb2,argv|
      '\<sup\>'
    end
    h.register(EB::HOOK_END_SUPERSCRIPT) do |eb2,argv|
      '\</sup\>'
    end
    h.register(EB::HOOK_BEGIN_NO_NEWLINE) do |eb2,argv|
      '\<span class=\"nonewline\"\>'
    end
    h.register(EB::HOOK_END_NO_NEWLINE) do |eb2,argv|
      '\</span\>'
    end
    h.register(EB::HOOK_BEGIN_REFERENCE) do |eb2,argv|
      '\<span class=\"reference\"\>\<a dummy\>'
    end
    h.register(EB::HOOK_END_REFERENCE) do |eb2,argv|
      dictlist = ''
      self.dict.each do |dict|
	dictlist += "&dict=#{dict.to_i}"
      end
      format('\</a href=\"./?book=%d&type=reference&page=%d&offset=%d%s\"\>\</span\>',book, argv[1], argv[2], dictlist)
    end
    return h
  end
end
