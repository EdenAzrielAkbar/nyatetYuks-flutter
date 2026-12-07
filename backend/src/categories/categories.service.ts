import {
  Injectable,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';

import { PrismaService } from '../prisma/prisma.service.js';
import { CreateCategoryDto } from './dto/create-category.dto.js';
import { UpdateCategoryDto } from './dto/update-category.dto.js';

@Injectable()
export class CategoriesService {
  constructor(private readonly prisma: PrismaService) {}

  async create(dto: CreateCategoryDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: dto.userId },
    });

    if (!user) {
      throw new NotFoundException('User tidak ditemukan');
    }

    const existingCategory = await this.prisma.category.findFirst({
      where: {
        userId: dto.userId,
        name: dto.name,
        type: dto.type,
      },
    });

    if (existingCategory) {
      throw new ConflictException('Kategori sudah tersedia');
    }

    return this.prisma.category.create({
      data: {
        userId: dto.userId,
        name: dto.name,
        type: dto.type,
      },
    });
  }

  async findAll(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user) {
      throw new NotFoundException('User tidak ditemukan');
    }

    return this.prisma.category.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });
  }

  async findOne(id: string, userId: string) {
    const category = await this.prisma.category.findFirst({
      where: {
        id,
        userId,
      },
    });

    if (!category) {
      throw new NotFoundException('Kategori tidak ditemukan');
    }

    return category;
  }

  async update(id: string, userId: string, dto: UpdateCategoryDto) {
    await this.findOne(id, userId);

    const name = dto.name;
    const type = dto.type;

    if (name !== undefined || type !== undefined) {
      const existingCategory = await this.prisma.category.findFirst({
        where: {
          userId,
          id: { not: id },
          name: name ?? (await this.findOne(id, userId)).name,
          type: type ?? (await this.findOne(id, userId)).type,
        },
      });

      if (existingCategory) {
        throw new ConflictException('Kategori sudah tersedia');
      }
    }

    return this.prisma.category.update({
      where: { id },
      data: {
        ...(dto.name !== undefined && { name: dto.name }),
        ...(dto.type !== undefined && { type: dto.type }),
      },
    });
  }

  async remove(id: string, userId: string) {
    await this.findOne(id, userId);

    try {
      await this.prisma.category.delete({
        where: { id },
      });

      return { message: 'Kategori berhasil dihapus' };
    } catch (error) {
      if (
        typeof error === 'object' &&
        error !== null &&
        'code' in error &&
        error.code === 'P2003'
      ) {
        throw new ConflictException(
          'Kategori tidak dapat dihapus karena masih memiliki transaksi',
        );
      }

      throw error;
    }
  }
}
