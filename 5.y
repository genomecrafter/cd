%{
#include <stdio.h>
#include <stdlib.h>

extern FILE *yyin;
typedef char *string;

struct {
	string res, op1, op2;
	char op;
} code[100];
int idx = -1;

string addToTable(string, string, char);
void targetCode();
int yylex();
int yyerror(const char *s);

%}

%union {char *exp;}
%token <exp> IDEN NUM
%token INT MAIN RETURN PRINTF
%type <exp> EXP

%left '+' '-'
%left '*' '/'

%%

PROGRAM : HEADER MAIN_FUNC ;

HEADER  : /* empty */ ;

/* Match: int main() { STMTS } */
MAIN_FUNC : INT MAIN '(' ')' '{' STMTS '}' ;

STMTS   : STMTS STMT
        | 
        ;

STMT    : EXP ';'
        | PRINTF '(' ANY_ARGS ')' ';'
        | RETURN EXP ';'
        | INT VAR_LIST ';'
        | IDEN '=' EXP ';' { addToTable($1, $3, '='); } /* Handle assignment here */
        ;

EXP     : EXP '+' EXP { $$ = addToTable($1, $3, '+'); }
        | EXP '-' EXP { $$ = addToTable($1, $3, '-'); }
        | EXP '*' EXP { $$ = addToTable($1, $3, '*'); }
        | EXP '/' EXP { $$ = addToTable($1, $3, '/'); }
        | '(' EXP ')' { $$ = $2; }
        | IDEN        { $$ = $1; }
        | NUM         { $$ = $1; }
        ;

VAR_LIST : IDEN 
         | VAR_LIST ',' IDEN 
         ;

ANY_ARGS : /* Simplified to allow anything inside printf */
         | IDEN 
         | NUM 
         | ANY_ARGS ',' ANY_ARGS 
         ;

%%

int yyerror(const char *s) {
	printf("Error %s", s);
	exit(0);
}

int main() {
	yyin = fopen("demo.c", "r");
	yyparse();
	printf("\nTarget code:\n");
	targetCode();
	return 0;
}

string addToTable(string op1, string op2, char op) {
    idx++;
    if(op == '=') {
        code[idx].op1 = op2; // The value (e.g., 45)
        code[idx].op2 = NULL;
        code[idx].res = op1; // The variable (e.g., a)
        code[idx].op = '=';
        return op1;
    } else {
        string res = malloc(10);
        sprintf(res, "T%d", idx);
        code[idx].op1 = op1;
        code[idx].op2 = op2;
        code[idx].op = op;
        code[idx].res = res;
        return res;
    }
}

void targetCode() {
    for(int i = 0; i <= idx; i++) {
        if(code[i].op == '=') {
            // Simple Assignment: a = 45
            printf("LOAD\t R1, %s\n", code[i].op1);
            printf("STORE\t %s, R1\n", code[i].res);
        } else {
            // Arithmetic: c = a + b
            char *instr;
            switch(code[i].op) {
                case '+': instr = "ADD"; break;
                case '-': instr = "SUB"; break;
                case '*': instr = "MUL"; break;
                case '/': instr = "DIV"; break;
                default:  instr = "UNKNOWN"; break;
            }
            printf("LOAD\t R1, %s\n", code[i].op1);
            printf("LOAD\t R2, %s\n", code[i].op2);
            printf("%s\t R3, R1, R2\n", instr);
            printf("STORE\t %s, R3\n", code[i].res);
        }
    }
}
