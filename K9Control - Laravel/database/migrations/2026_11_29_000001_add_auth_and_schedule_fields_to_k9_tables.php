<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('usuarios')) {
            Schema::table('usuarios', function (Blueprint $table) {
                if (!Schema::hasColumn('usuarios', 'password')) $table->string('password')->nullable();
                if (!Schema::hasColumn('usuarios', 'remember_token')) $table->rememberToken();
            });
        }

        if (Schema::hasTable('procedimientos')) {
            Schema::table('procedimientos', function (Blueprint $table) {
                if (!Schema::hasColumn('procedimientos', 'hora_inicio')) $table->time('hora_inicio')->nullable();
                if (!Schema::hasColumn('procedimientos', 'hora_fin')) $table->time('hora_fin')->nullable();
                if (!Schema::hasColumn('procedimientos', 'id_especialista')) $table->unsignedInteger('id_especialista')->nullable()->index();
                if (!Schema::hasColumn('procedimientos', 'notas')) $table->string('notas', 500)->nullable();
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('procedimientos')) {
            Schema::table('procedimientos', function (Blueprint $table) {
                foreach (['hora_inicio', 'hora_fin', 'id_especialista', 'notas'] as $column) {
                    if (Schema::hasColumn('procedimientos', $column)) $table->dropColumn($column);
                }
            });
        }
        if (Schema::hasTable('usuarios')) {
            Schema::table('usuarios', function (Blueprint $table) {
                foreach (['password', 'remember_token'] as $column) {
                    if (Schema::hasColumn('usuarios', $column)) $table->dropColumn($column);
                }
            });
        }
    }
};
