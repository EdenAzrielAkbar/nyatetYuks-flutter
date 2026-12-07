import { Injectable, NotFoundException } from '@nestjs/common';

import { PrismaService } from '../prisma/prisma.service.js';
import { CreateTransactionDto } from './dto/create-transaction.dto.js';
import { UpdateTransactionDto } from './dto/update-transaction.dto.js';

@Injectable()
export class TransactionsService {
  constructor(private readonly prisma: PrismaService) {}

  // CREATE
  async create(dto: CreateTransactionDto) {
    const category = await this.prisma.category.findFirst({
      where: {
        id: dto.categoryId,
        userId: dto.userId,
      },
    });

    if (!category) {
      throw new NotFoundException(
        'Kategori tidak ditemukan atau bukan milik user ini',
      );
    }

    return this.prisma.transaction.create({
      data: {
        categoryId: dto.categoryId,
        title: dto.title,
        amount: dto.amount,
        date: new Date(dto.date),
        note: dto.note,
      },
      include: {
        category: {
          select: {
            id: true,
            name: true,
            type: true,
          },
        },
      },
    });
  }

  // READ ALL
  async findAll(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user) {
      throw new NotFoundException('User tidak ditemukan');
    }

    return this.prisma.transaction.findMany({
      where: {
        category: {
          userId,
        },
      },
      include: {
        category: {
          select: {
            id: true,
            name: true,
            type: true,
          },
        },
      },
      orderBy: {
        date: 'desc',
      },
    });
  }

  // READ ONE
  async findOne(id: string, userId: string) {
    const transaction = await this.prisma.transaction.findFirst({
      where: {
        id,
        category: {
          userId,
        },
      },
      include: {
        category: {
          select: {
            id: true,
            name: true,
            type: true,
          },
        },
      },
    });

    if (!transaction) {
      throw new NotFoundException('Transaksi tidak ditemukan');
    }

    return transaction;
  }

  // UPDATE
  async update(id: string, userId: string, dto: UpdateTransactionDto) {
    await this.findOne(id, userId);

    if (dto.categoryId) {
      const category = await this.prisma.category.findFirst({
        where: {
          id: dto.categoryId,
          userId,
        },
      });

      if (!category) {
        throw new NotFoundException(
          'Kategori tujuan tidak ditemukan atau bukan milik user ini',
        );
      }
    }

    return this.prisma.transaction.update({
      where: { id },
      data: {
        ...(dto.categoryId !== undefined && {
          categoryId: dto.categoryId,
        }),
        ...(dto.title !== undefined && {
          title: dto.title,
        }),
        ...(dto.amount !== undefined && {
          amount: dto.amount,
        }),
        ...(dto.date !== undefined && {
          date: new Date(dto.date),
        }),
        ...(dto.note !== undefined && {
          note: dto.note,
        }),
      },
      include: {
        category: {
          select: {
            id: true,
            name: true,
            type: true,
          },
        },
      },
    });
  }

  // DELETE
  async remove(id: string, userId: string) {
    await this.findOne(id, userId);

    await this.prisma.transaction.delete({
      where: { id },
    });

    return {
      message: 'Transaksi berhasil dihapus',
    };
  }
}
