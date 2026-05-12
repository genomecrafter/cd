%{
#include <string.h>
#include "y.tab.h"
%}

%%
"#include"[ ]*<[^>]+>          { /* Ignore include directives */ }
"int"                          { return INT; }
"main"                         { return MAIN; }
"return"                       { return RETURN; }
"printf"                       { return PRINTF; }

[a-zA-Z_][a-zA-Z_0-9]* {
    yylval.exp = strdup(yytext);
    return IDEN;
}

[0-9]+ {
    yylval.exp = strdup(yytext);
    return NUM;
}

\"[^\"]*\"                     { /* Ignore string literals in printf */ }

[-+*/=]                        { return yytext[0]; }
[()|{},;]                      { return yytext[0]; }

[ \t\n]+                       { ; /* Ignore whitespace */ }

.                              { return yytext[0]; }
%%
