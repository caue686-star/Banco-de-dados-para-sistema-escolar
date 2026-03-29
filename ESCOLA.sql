drop  database if exists escola;
create database escola;
use escola;

CREATE TABLE alunos (
    pk_id_aluno int primary key auto_increment,
    codigo_cm VARCHAR(20) UNIQUE NOT NULL COMMENT 'Equivalente ao CM do Python',
    nome_aluno VARCHAR(120) NOT NULL,
    cpf_aluno CHAR(11) UNIQUE NOT NULL,
    data_nascimento DATE NOT NULL,
    sexo ENUM('Masculino', 'Feminino') NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    status_aluno VARCHAR(20) NOT NULL DEFAULT 'ativo' 
        CHECK(status_aluno IN ('ativo', 'transferido', 'evadido', 'concluinte')),
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    ultima_atualizacao DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE responsaveis (
    pk_id_responsavel int primary key auto_increment,
    codigo_cmr varchar(20) unique not null comment 'Equivalente ao CMR do Python',
    nome_responsavel varchar(120) not null,
    cpf_responsavel char(11) UNIQUE NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE aluno_responsavel (
    fk_id_aluno int not null,
    fk_id_responsavel int not null,
    grau_parentesco varchar(50) not null COMMENT 'Mãe, Pai, Avó, Responsável Legal, etc.',
    principal BOOLEAN DEFAULT FALSE COMMENT 'Define se é o responsável financeiro/principal',
    primary key (fk_id_aluno, fk_id_responsavel),
    foreign key (fk_id_aluno) references alunos(pk_id_aluno) on delete cascade,
    foreign key (fk_id_responsavel) references responsaveis(pk_id_responsavel) on delete cascade
);

create table cursos(
pk_id_cursos int primary key not null auto_increment,
nome_curso varchar(20)unique not null,
segmento varchar(30) not null,
carga_anual int not null check(carga_anual > 0)
);

create table disciplina(
pk_id_disciplina int primary key not null auto_increment,
nome_disciplina varchar(50) not null,
fk_id_cursos int not null,
carga_semanal int not null check(carga_semanal > 0),
constraint uq_disciplina_curso UNIQUE (nome_disciplina, fk_id_cursos),
foreign key (fk_id_cursos)references cursos(pk_id_cursos)
);

create table turma(
pk_id_turma int primary key not null auto_increment,
fk_id_cursos int not null,
nome_turma varchar(20) not null comment 'exemplo: 2a, 2b...',
status_turma enum('ativa', 'encerrada') default 'ativa',
turno varchar(15) not null comment 'manhã, tarde, noite', 
ano_letivo int not null,
capacidade_max int not null check (capacidade_max > 0),
foreign key(fk_id_cursos) references cursos(pk_id_cursos)
);

create table matricula(
pk_id_matricula int primary key not null auto_increment,
fk_id_aluno int not null,
fk_id_turma int not null,
data_matricula date not null,
status_matricula varchar(20) not null check (status_matricula in ('ativa','trancada','cancelada','concluida')),
ano_letivo int not null,
data_criacao datetime default current_timestamp comment 'criacao do registro',
ultima_atualizacao datetime default current_timestamp comment 'a ultima atualizacao do registro',
constraint uq_aluno_turma UNIQUE (fk_id_aluno, fk_id_turma),
foreign key(fk_id_aluno) references alunos(pk_id_aluno),
foreign key(fk_id_turma) references turma(pk_id_turma)
);
create table notas(
pk_id_nota int primary key not null auto_increment,
fk_id_disciplina int not null,
fk_id_matricula int not null,
periodo varchar(20) not null comment '1o semestre, 2o semestre [...]',
nota decimal(4,2) not null check(nota between 0 and 10),
nt_recuperacao DECIMAL(4,2) null CHECK (nt_recuperacao BETWEEN 0 AND 10),
data_lancamento date not null,
data_criacao datetime default current_timestamp comment 'criacao e publicacao das notas',
data_atualizacao datetime default current_timestamp comment 'alteração das notas publicadas',
foreign key (fk_id_matricula) references matricula(pk_id_matricula),
foreign key (fk_id_disciplina)references disciplina(pk_id_disciplina)
);

create table faltas(
pk_id_faltas int primary key not null auto_increment,
fk_id_matricula int not null,
fk_id_disciplina int not null,
data_falta date not null,
justificada     BOOLEAN NOT NULL DEFAULT FALSE,
observacao varchar(200) null comment 'observacao pelo motivo da(s) falta(s)',
data_criacao datetime default current_timestamp,
ultima_atualizacao datetime default current_timestamp  on update current_timestamp,
foreign key (fk_id_disciplina) references disciplina(pk_id_disciplina),
foreign key (fk_id_matricula) references matricula(pk_id_matricula)
);

create table grade_horaria(
pk_id_grade int primary key not null auto_increment,
fk_id_turma int not null,
fk_id_disciplina int not null,
dia_semana varchar(15) not null,
horario_inicio time not null,
horario_fim time not null,
ano_letivo int not null,
constraint uq_grade_horario unique (fk_id_turma, dia_semana, horario_inicio),
foreign key (fk_id_turma) references turma (pk_id_turma),
foreign key (fk_id_disciplina) references disciplina (pk_id_disciplina)
);